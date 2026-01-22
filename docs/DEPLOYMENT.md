# Odoo 19 Production Deployment Guide

This guide covers deploying Odoo 19 using Docker with production-grade configurations.

## Prerequisites

- **System Requirements:**
  - Ubuntu 20.04+ or RHEL 8+
  - 4+ CPU cores
  - 8+ GB RAM
  - 120+ GB disk space

- **Software Requirements:**
  - Docker 20.10+
  - Docker Compose 2.0+

## Quick Start

### Single Instance Deployment

```bash
# Deploy production instance on port 10019
sudo bash scripts/run.sh -n production -p 10019 -c 20019
```

### Multiple Instances

```bash
# Production instance
sudo bash scripts/run.sh -n production -p 10019 -c 20019

# Staging instance
sudo bash scripts/run.sh -n staging -p 10020 -c 20020

# Development instance
sudo bash scripts/run.sh -n dev -p 10021 -c 20021
```

## Detailed Deployment Steps

### 1. System Preparation

```bash
# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# Install Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/download/v2.24.0/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# Add user to docker group
sudo usermod -aG docker $USER
```

### 2. Repository Setup

```bash
git clone https://github.com/your-username/odoo19-docker-production.git
cd odoo19-docker-production
```

### 3. Deployment

The `run.sh` script handles:
- Port validation
- Secure password generation
- Kernel optimization
- Instance creation
- Service deployment

### 4. SSL/TLS Configuration

See [SSL/TLS Setup Guide](SSL-TLS.md) for certificate configuration.

## Post-Deployment

### Access Odoo

- **Web Interface:** `http://localhost:{PORT}`
- **Admin Password:** Check deployment summary or instance `.env` file

### Service Management

```bash
# Navigate to instance directory
cd instances/{instance_name}

# View logs
docker-compose logs -f

# Restart services
docker-compose restart

# Stop instance
docker-compose down

# Start instance
docker-compose up -d
```

### Backup Management

```bash
# Manual backup
docker-compose exec backup /backup.sh

# Restore from backup
bash scripts/restore.sh /path/to/backup.tar.gz
```

## Monitoring

### Health Checks

All services include health checks:
- PostgreSQL: Database connectivity
- Odoo: Web interface availability
- Nginx: Proxy health endpoint

### Logs

```bash
# View all logs
docker-compose logs -f

# View specific service logs
docker-compose logs -f odoo
docker-compose logs -f db
docker-compose logs -f nginx
```

## Scaling

### Resource Allocation

Adjust resources in `docker-compose.yml`:

```yaml
odoo:
  deploy:
    resources:
      limits:
        cpus: '2.0'
        memory: 4G
      reservations:
        cpus: '1.0'
        memory: 2G
```

### Worker Configuration

Modify `ODOO_WORKERS` in `.env` file based on load.

## Troubleshooting

See [Troubleshooting Guide](TROUBLESHOOTING.md) for common issues.

## Security Considerations

- Change default admin password
- Configure SSL/TLS certificates
- Review firewall settings
- Regular backup verification
- Monitor logs for suspicious activity

## Performance Tuning

- Adjust worker count based on CPU cores
- Configure PostgreSQL memory settings
- Enable Redis caching for sessions
- Optimize Nginx proxy settings