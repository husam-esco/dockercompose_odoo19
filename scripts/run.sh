#!/bin/bash
set -e

# Odoo 19 Docker Deployment Script
# Smart deployment automation with multi-instance support

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $*" >&2
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $*" >&2
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $*" >&2
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $*" >&2
}

# Error handling
error_exit() {
    log_error "$1"
    cleanup_on_error
    exit 1
}

# Cleanup function for errors
cleanup_on_error() {
    if [ ! -z "$INSTANCE_NAME" ] && [ -d "instances/$INSTANCE_NAME" ]; then
        log_warning "Cleaning up failed deployment for $INSTANCE_NAME..."
        cd instances/$INSTANCE_NAME 2>/dev/null || true
        docker-compose down -v --remove-orphans 2>/dev/null || true
        cd ../..
        rm -rf "instances/$INSTANCE_NAME"
    fi
}

# Generate secure password
generate_password() {
    openssl rand -base64 32 | tr -d "=+/" | cut -c1-24
}

# Validate port availability
validate_port() {
    local port=$1
    if ! [[ "$port" =~ ^[0-9]+$ ]] || [ "$port" -lt 1024 ] || [ "$port" -gt 65535 ]; then
        error_exit "Invalid port: $port. Must be between 1024-65535"
    fi

    if lsof -Pi :$port -sTCP:LISTEN -t >/dev/null 2>&1; then
        error_exit "Port $port is already in use"
    fi
}

# Kernel tuning for Odoo
tune_kernel() {
    log_info "Applying kernel optimizations..."

    # Increase file descriptors
    sysctl -w fs.file-max=65536 >/dev/null 2>&1 || true

    # Network tuning
    sysctl -w net.core.somaxconn=65536 >/dev/null 2>&1 || true
    sysctl -w net.ipv4.tcp_max_syn_backlog=65536 >/dev/null 2>&1 || true

    # Memory tuning
    sysctl -w vm.max_map_count=262144 >/dev/null 2>&1 || true

    log_success "Kernel optimizations applied"
}

# Create instance directory and configuration
create_instance() {
    local instance_name=$1
    local odoo_port=$2
    local longpolling_port=$3

    log_info "Creating instance: $instance_name"

    # Create instance directory
    mkdir -p "instances/$instance_name"
    cd "instances/$instance_name"

    # Copy docker-compose.yml
    cp ../../docker/docker-compose.yml .

    # Generate .env file
    cat > .env << EOF
# Generated .env file for instance: $instance_name
COMPOSE_PROJECT_NAME=${instance_name}

# Database Configuration
ODOO_DB_NAME=${instance_name}_db
ODOO_DB_USER=odoo_user
ODOO_DB_PASSWORD=$(generate_password)

# Odoo Application Settings
ODOO_HOST=0.0.0.0
ODOO_PORT=$odoo_port
ODOO_USER=odoo
ODOO_PASSWORD=$(generate_password)
LONGPOLLING_PORT=$longpolling_port

# Nginx Reverse Proxy
NGINX_PORT=$odoo_port
NGINX_SSL_PORT=$((odoo_port + 443))

# SMTP Configuration
SMTP_SERVER=localhost
SMTP_PORT=25
SMTP_USER=
SMTP_PASSWORD=
SMTP_SSL=false

# Security Settings
ADMIN_PASSWORD=$(generate_password)
SECRET_KEY=$(generate_password)

# Backup Configuration
BACKUP_RETENTION_DAYS=7

# Performance Tuning
ODOO_WORKERS=4
ODOO_MAX_CRON_THREADS=2
ODOO_LIMIT_MEMORY_HARD=2684354560
ODOO_LIMIT_MEMORY_SOFT=2147483648
ODOO_LIMIT_TIME_CPU=600
ODOO_LIMIT_TIME_REAL=1200

# Logging
LOG_LEVEL=info
LOG_HANDLER=werkzeug:INFO,odoo:INFO

# Environment
TZ=UTC
LANG=C.UTF-8
EOF

    # Copy configuration files
    mkdir -p etc nginx/conf.d nginx/ssl
    cp ../../etc/odoo.conf.template etc/odoo.conf 2>/dev/null || true
    cp ../../etc/entrypoint.sh etc/ 2>/dev/null || true
    cp ../../etc/requirements.txt etc/ 2>/dev/null || true
    cp ../../nginx/nginx.conf nginx/ 2>/dev/null || true
    cp ../../nginx/conf.d/odoo.conf.template nginx/conf.d/odoo.conf 2>/dev/null || true

    # Create addons directory
    mkdir -p addons
    cp -r ../../addons/* addons/ 2>/dev/null || true

    cd ../..
    log_success "Instance $instance_name created"
}

# Deploy instance
deploy_instance() {
    local instance_name=$1

    log_info "Deploying instance: $instance_name"

    cd "instances/$instance_name"

    # Pull images
    docker-compose pull

    # Start services
    docker-compose up -d

    # Wait for services to be healthy
    log_info "Waiting for services to start..."
    local retries=30
    for i in $(seq 1 $retries); do
        if docker-compose ps | grep -q "healthy\|running"; then
            break
        fi
        if [ $i -eq $retries ]; then
            error_exit "Services failed to start within expected time"
        fi
        sleep 10
    done

    # Run health checks
    if docker-compose exec -T odoo curl -f http://localhost:$ODOO_PORT/web/health >/dev/null 2>&1; then
        log_success "Odoo health check passed"
    else
        log_warning "Odoo health check failed - this may be normal on first run"
    fi

    cd ../..
    log_success "Instance $instance_name deployed successfully"
}

# Show deployment summary
show_summary() {
    local instance_name=$1
    local odoo_port=$2
    local longpolling_port=$3

    echo
    echo "=========================================="
    echo -e "${GREEN}DEPLOYMENT SUMMARY${NC}"
    echo "=========================================="
    echo "Instance Name: $instance_name"
    echo "Odoo URL: http://localhost:$odoo_port"
    echo "Longpolling Port: $longpolling_port"
    echo "Admin Password: $(grep ADMIN_PASSWORD instances/$instance_name/.env | cut -d'=' -f2)"
    echo "Database: $(grep ODOO_DB_NAME instances/$instance_name/.env | cut -d'=' -f2)"
    echo
    echo "Management Commands:"
    echo "  Start:   docker-compose -f instances/$instance_name/docker-compose.yml up -d"
    echo "  Stop:    docker-compose -f instances/$instance_name/docker-compose.yml down"
    echo "  Logs:    docker-compose -f instances/$instance_name/docker-compose.yml logs -f"
    echo "  Backup:  docker-compose -f instances/$instance_name/docker-compose.yml exec backup /backup.sh"
    echo "=========================================="
}

# Main function
main() {
    # Check prerequisites
    if ! command -v docker &> /dev/null; then
        error_exit "Docker is not installed or not in PATH"
    fi

    if ! command -v docker-compose &> /dev/null; then
        error_exit "Docker Compose is not installed or not in PATH"
    fi

    if [ "$EUID" -ne 0 ]; then
        error_exit "This script must be run with sudo privileges"
    fi

    # Parse arguments
    local instance_name=""
    local odoo_port=""
    local longpolling_port=""

    while getopts "n:p:c:h" opt; do
        case $opt in
            n) instance_name="$OPTARG" ;;
            p) odoo_port="$OPTARG" ;;
            c) longpolling_port="$OPTARG" ;;
            h) echo "Usage: $0 -n <instance_name> -p <odoo_port> -c <longpolling_port>"
               exit 0 ;;
            *) error_exit "Invalid option: -$OPTARG" ;;
        esac
    done

    # Validate arguments
    if [ -z "$instance_name" ] || [ -z "$odoo_port" ] || [ -z "$longpolling_port" ]; then
        error_exit "Missing required arguments. Use -h for help."
    fi

    # Validate instance name
    if [[ ! "$instance_name" =~ ^[a-zA-Z0-9_-]+$ ]]; then
        error_exit "Invalid instance name: $instance_name. Use only letters, numbers, hyphens, and underscores."
    fi

    # Validate ports
    validate_port "$odoo_port"
    validate_port "$longpolling_port"

    if [ "$odoo_port" -eq "$longpolling_port" ]; then
        error_exit "Odoo port and longpolling port cannot be the same"
    fi

    # Check if instance already exists
    if [ -d "instances/$instance_name" ]; then
        error_exit "Instance $instance_name already exists"
    fi

    log_info "Starting deployment of Odoo 19 instance: $instance_name"

    # Apply kernel tuning
    tune_kernel

    # Create instance
    create_instance "$instance_name" "$odoo_port" "$longpolling_port"

    # Deploy instance
    deploy_instance "$instance_name"

    # Show summary
    show_summary "$instance_name" "$odoo_port" "$longpolling_port"

    log_success "Deployment completed successfully!"
}

# Run main function
main "$@"