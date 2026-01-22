# Odoo Docker Commands Reference

Complete command reference for managing Odoo Docker deployments.

## Deployment Commands

### Single Instance Deployment
```bash
sudo bash scripts/run.sh -n production -p 10019 -c 20019
```

### Multiple Instances
```bash
sudo bash scripts/run.sh -n prod -p 10019 -c 20019
sudo bash scripts/run.sh -n staging -p 10020 -c 20020
sudo bash scripts/run.sh -n dev -p 10021 -c 20021
```

### Custom Configuration
```bash
# Copy and modify .env template
cp examples/.env.example instances/myinstance/.env
# Edit .env file with custom settings
nano instances/myinstance/.env
# Deploy
cd instances/myinstance && docker-compose up -d
```

## Service Management

### Start Services
```bash
cd instances/{instance_name}
docker-compose up -d
```

### Stop Services
```bash
cd instances/{instance_name}
docker-compose down
```

### Restart Services
```bash
cd instances/{instance_name}
docker-compose restart
```

### View Service Status
```bash
cd instances/{instance_name}
docker-compose ps
```

## Logging Commands

### View All Logs
```bash
cd instances/{instance_name}
docker-compose logs -f
```

### View Specific Service Logs
```bash
# Odoo logs
docker-compose logs -f odoo

# Database logs
docker-compose logs -f db

# Nginx logs
docker-compose logs -f nginx

# Backup logs
docker-compose logs -f backup
```

### Follow Logs with Timestamps
```bash
docker-compose logs -f --timestamps
```

### Tail Last N Lines
```bash
docker-compose logs --tail=100 -f
```

## Database Commands

### Connect to Database
```bash
cd instances/{instance_name}
docker-compose exec db psql -U odoo_user -d odoo_db
```

### Database Backup
```bash
cd instances/{instance_name}
docker-compose exec db pg_dump -U odoo_user odoo_db > backup.sql
```

### Database Restore
```bash
cd instances/{instance_name}
docker-compose exec -T db psql -U odoo_user -d odoo_db < backup.sql
```

### Database Health Check
```bash
cd instances/{instance_name}
docker-compose exec db pg_isready -U odoo_user -d odoo_db
```

## Odoo Management

### Access Odoo Shell
```bash
cd instances/{instance_name}
docker-compose exec odoo python3 -c "import odoo; print('Odoo shell')"
```

### Update Modules
```bash
cd instances/{instance_name}
docker-compose exec odoo odoo -c /etc/odoo/odoo.conf -u all --stop-after-init
```

### Install Module
```bash
cd instances/{instance_name}
docker-compose exec odoo odoo -c /etc/odoo/odoo.conf -i module_name --stop-after-init
```

### Odoo Health Check
```bash
curl -f http://localhost:{PORT}/web/health
```

## Backup & Restore

### Automated Backup
```bash
cd instances/{instance_name}
docker-compose exec backup /backup.sh
```

### Manual Backup
```bash
bash scripts/backup.sh instances/{instance_name}
```

### Restore Backup
```bash
bash scripts/restore.sh /path/to/backup.tar.gz instances/{instance_name}
```

### List Backups
```bash
ls -la instances/{instance_name}/backups/
```

## Container Management

### Enter Container Shell
```bash
# Odoo container
cd instances/{instance_name}
docker-compose exec odoo bash

# Database container
docker-compose exec db bash

# Nginx container
docker-compose exec nginx sh
```

### View Container Resource Usage
```bash
docker stats $(docker-compose ps -q)
```

### Clean Up Containers
```bash
# Stop and remove containers
docker-compose down

# Remove volumes
docker-compose down -v

# Remove images
docker-compose down --rmi all
```

## System Maintenance

### Update Images
```bash
cd instances/{instance_name}
docker-compose pull
docker-compose up -d
```

### View Disk Usage
```bash
docker system df
```

### Clean Up Docker System
```bash
docker system prune -a --volumes
```

### Kernel Tuning Check
```bash
sysctl fs.file-max
sysctl net.core.somaxconn
sysctl vm.max_map_count
```

## Monitoring Commands

### Container Health
```bash
cd instances/{instance_name}
docker-compose ps
```

### Service Health Checks
```bash
# Nginx health
curl http://localhost:{NGINX_PORT}/health

# Odoo health
curl http://localhost:{ODOO_PORT}/web/health
```

### Resource Monitoring
```bash
# System resources
top
htop

# Docker resources
docker stats

# Disk usage
df -h
du -sh instances/{instance_name}
```

## Troubleshooting Commands

### Check Container Logs for Errors
```bash
cd instances/{instance_name}
docker-compose logs | grep -i error
```

### Restart Failed Services
```bash
cd instances/{instance_name}
docker-compose restart odoo
```

### Rebuild Containers
```bash
cd instances/{instance_name}
docker-compose build --no-cache
docker-compose up -d
```

### Network Diagnostics
```bash
# Check network connectivity
docker-compose exec odoo ping db

# Check port availability
netstat -tlnp | grep :{PORT}
```

## Security Commands

### Change Admin Password
```bash
cd instances/{instance_name}
# Edit .env file
nano .env
# Update ADMIN_PASSWORD
# Restart services
docker-compose restart odoo
```

### SSL Certificate Check
```bash
openssl s_client -connect localhost:{SSL_PORT} -servername localhost
```

### Firewall Status
```bash
sudo ufw status
sudo iptables -L
```