cat > README.md << 'EOF'
# Odoo 19 Production Deployment with Docker

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Docker](https://img.shields.io/badge/Docker-v20+-blue.svg)](https://www.docker.com/)
[![Odoo](https://img.shields.io/badge/Odoo-19.0-green.svg)](https://www.odoo.com/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-blue.svg)](https://www.postgresql.org/)

Production-ready, scalable Odoo 19 deployment infrastructure with Docker, PostgreSQL, 
Nginx reverse proxy, automated backups, and support for multiple instances on a single server.

## 🚀 Quick Start
```bash
# 1. Clone repository
git clone https://github.com/your-username/odoo19-docker-production.git
cd odoo19-docker-production

# 2. Deploy (requires sudo and Docker)
sudo bash scripts/run.sh -n production_1 -p 10019 -c 20019

# 3. Access Odoo
# Browser: http://localhost:10019
```

## ✨ Features

✅ **Security**
- Auto-generated secure credentials
- Environment-based configuration (never hardcoded)
- SSL/TLS support with multiple certificate options
- Network isolation with Docker networks

✅ **Reliability**
- Health checks on all services
- Automated daily backups (outside containers)
- Graceful shutdown and recovery
- Multi-instance support

✅ **Operations**
- Single-command deployment
- Persistent logging (survives restarts)
- Easy backup/restore procedures
- Comprehensive documentation

✅ **Performance**
- PostgreSQL 16 with optimization
- Nginx reverse proxy with caching
- Configurable Odoo workers
- Resource limits and monitoring

## 📋 Prerequisites

- Docker 20.10+
- Docker Compose 2.0+
- Ubuntu/Debian 20.04+ or RHEL 8+
- 4+ CPU cores
- 8+ GB RAM
- 120+ GB disk space

**Install:** [Docker Documentation](https://docs.docker.com/get-docker/)

## 📚 Documentation

- [Deployment Guide](docs/DEPLOYMENT.md) - Step-by-step deployment
- [Commands Reference](docs/COMMANDS.md) - All CLI commands
- [Security Guide](docs/SECURITY.md) - Security best practices
- [SSL/TLS Setup](docs/SSL-TLS.md) - Certificate configuration
- [Troubleshooting](docs/TROUBLESHOOTING.md) - Common issues & fixes
- [Architecture](docs/ARCHITECTURE.md) - System design

## 🔧 Deployment Examples

### Single Instance (Development)
```bash
sudo bash scripts/run.sh -n dev -p 10019 -c 20019
```

### Multiple Instances (Production + Staging + Dev)
```bash
sudo bash scripts/run.sh -n production -p 10019 -c 20019
sudo bash scripts/run.sh -n staging -p 10020 -c 20020
sudo bash scripts/run.sh -n dev -p 10021 -c 20021
```

## 📊 Project Structure