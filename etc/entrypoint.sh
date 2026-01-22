#!/bin/bash
set -e

# Odoo 19 Docker Entrypoint Script
# Comprehensive error handling, logging, database checks, and graceful shutdown

# Logging function with timestamps
log() {
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] $*" >&2
}

# Error handling
error_exit() {
    log "ERROR: $1"
    exit 1
}

# Graceful shutdown handler
shutdown() {
    log "Received shutdown signal, stopping Odoo gracefully..."
    if [ ! -z "$ODOO_PID" ]; then
        kill -TERM "$ODOO_PID" 2>/dev/null || true
        wait "$ODOO_PID" 2>/dev/null || true
    fi
    log "Odoo stopped"
    exit 0
}

# Set up signal handlers
trap shutdown SIGTERM SIGINT

# Function to check database connectivity with retry logic
wait_for_db() {
    local host=${ODOO_DB_HOST:-db}
    local port=${ODOO_DB_PORT:-5432}
    local user=${ODOO_DB_USER}
    local db=${ODOO_DB_NAME}
    local password=${ODOO_DB_PASSWORD}
    local retries=30
    local wait_time=10

    log "Waiting for database at ${host}:${port}..."

    for i in $(seq 1 $retries); do
        if PGPASSWORD="$password" psql -h "$host" -p "$port" -U "$user" -d "$db" -c "SELECT 1;" >/dev/null 2>&1; then
            log "Database is ready!"
            return 0
        fi
        log "Database not ready, attempt $i/$retries. Waiting ${wait_time}s..."
        sleep $wait_time
    done

    error_exit "Database connection failed after $retries attempts"
}

# Install Python dependencies if requirements.txt exists
install_dependencies() {
    if [ -f "/mnt/extra-addons/requirements.txt" ]; then
        log "Installing Python dependencies from /mnt/extra-addons/requirements.txt..."
        pip install --no-cache-dir -r /mnt/extra-addons/requirements.txt || error_exit "Failed to install Python dependencies"
        log "Python dependencies installed successfully"
    fi

    if [ -f "/etc/odoo/requirements.txt" ]; then
        log "Installing additional Python dependencies from /etc/odoo/requirements.txt..."
        pip install --no-cache-dir -r /etc/odoo/requirements.txt || error_exit "Failed to install additional dependencies"
        log "Additional dependencies installed successfully"
    fi
}

# Initialize database if needed
init_database() {
    log "Checking if database needs initialization..."

    # Check if database exists and has tables
    local table_count
    table_count=$(PGPASSWORD="$ODOO_DB_PASSWORD" psql -h "$ODOO_DB_HOST" -p "$ODOO_DB_PORT" -U "$ODOO_DB_USER" -d "$ODOO_DB_NAME" -t -c "SELECT count(*) FROM information_schema.tables WHERE table_schema = 'public';" 2>/dev/null || echo "0")

    if [ "$table_count" -eq "0" ]; then
        log "Database appears to be empty. Odoo will initialize it on first run."
    else
        log "Database already contains tables. Skipping initialization."
    fi
}

# Main execution
main() {
    log "Starting Odoo 19 Docker entrypoint..."

    # Export environment variables for Odoo
    export PGPASSWORD="$ODOO_DB_PASSWORD"

    # Wait for database
    wait_for_db

    # Install dependencies
    install_dependencies

    # Initialize database if needed
    init_database

    # Set proper permissions
    log "Setting proper permissions..."
    chown -R odoo:odoo /var/lib/odoo 2>/dev/null || true
    mkdir -p /var/log/odoo
    chown -R odoo:odoo /var/log/odoo 2>/dev/null || true

    # Start Odoo
    log "Starting Odoo server..."
    exec gosu odoo "$@" &
    ODOO_PID=$!

    # Wait for Odoo to start
    sleep 5

    # Check if Odoo is running
    if kill -0 "$ODOO_PID" 2>/dev/null; then
        log "Odoo started successfully with PID $ODOO_PID"
    else
        error_exit "Odoo failed to start"
    fi

    # Wait for the process
    wait "$ODOO_PID"
}

# Run main function with all arguments
main "$@"