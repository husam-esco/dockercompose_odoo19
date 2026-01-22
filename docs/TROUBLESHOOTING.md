# Troubleshooting Guide

Common issues and solutions for Odoo Docker deployments.

## Deployment Issues

### Port Already in Use

**Error:** `Port XXXX is already in use`

**Solution:**
```bash
# Check what's using the port
sudo lsof -i :XXXX
sudo netstat -tlnp | grep :XXXX

# Kill the process
sudo kill -9 PID

# Or use different ports
sudo bash scripts/run.sh -n instance -p NEW_PORT -c NEW_LONGPOLLING_PORT
```

### Permission Denied

**Error:** `Permission denied` or `docker: Got permission denied`

**Solution:**
```bash
# Add user to docker group
sudo usermod -aG docker $USER

# Restart session or run:
newgrp docker
```

### Insufficient Resources

**Error:** `insufficient resources` or container crashes

**Solution:**
- Check system resources: `free -h`, `df -h`
- Increase memory limits in `docker-compose.yml`
- Reduce worker count in `.env`

## Service Startup Issues

### Database Connection Failed

**Symptoms:** Odoo fails to start, logs show DB connection errors

**Solutions:**
```bash
# Check database status
cd instances/{instance_name}
docker-compose logs db

# Verify database is healthy
docker-compose ps

# Restart database
docker-compose restart db

# Check database connectivity
docker-compose exec db pg_isready -U odoo_user -d odoo_db
```

### Odoo Won't Start

**Symptoms:** Odoo container keeps restarting

**Check logs:**
```bash
cd instances/{instance_name}
docker-compose logs -f odoo
```

**Common causes:**
- Database not ready: Wait for DB health check
- Configuration errors: Check `odoo.conf`
- Missing dependencies: Check `requirements.txt`

### Nginx Configuration Errors

**Symptoms:** Nginx fails to start, config test fails

**Solutions:**
```bash
# Test configuration
cd instances/{instance_name}
docker-compose exec nginx nginx -t

# Check logs
docker-compose logs nginx

# Common fixes:
# - Check port conflicts
# - Verify upstream server names
# - Check SSL certificate paths
```

## Performance Issues

### Slow Response Times

**Diagnose:**
```bash
# Check resource usage
docker stats $(docker-compose ps -q)

# Monitor database queries
docker-compose exec db ps aux | grep postgres

# Check Odoo workers
docker-compose exec odoo ps aux | grep odoo
```

**Solutions:**
- Increase worker count in `.env`
- Add more CPU/memory resources
- Enable database query logging
- Check for memory leaks

### High Memory Usage

**Solutions:**
- Reduce `ODOO_WORKERS` in `.env`
- Adjust memory limits in `docker-compose.yml`
- Enable memory monitoring: `limit_memory_hard`, `limit_memory_soft`

### Database Slow Queries

**Diagnose:**
```bash
# Enable query logging in PostgreSQL
docker-compose exec db psql -U odoo_user -d odoo_db -c "ALTER SYSTEM SET log_statement = 'all';"
docker-compose restart db
```

**Solutions:**
- Add database indexes
- Optimize Odoo configuration
- Consider PostgreSQL tuning

## Networking Issues

### Cannot Access Web Interface

**Symptoms:** Browser cannot connect to Odoo

**Checks:**
```bash
# Check service status
cd instances/{instance_name}
docker-compose ps

# Test local connectivity
curl http://localhost:{PORT}/web/health

# Check firewall
sudo ufw status
sudo iptables -L

# Verify port mapping
docker-compose port odoo {ODOO_PORT}
```

### Longpolling Not Working

**Symptoms:** Chat/im notifications not working

**Solutions:**
- Check longpolling port configuration
- Verify Nginx proxy settings for WebSocket
- Check browser console for connection errors

## SSL/TLS Issues

### Certificate Errors

**Symptoms:** SSL handshake failures

**Solutions:**
```bash
# Check certificate validity
openssl x509 -in /path/to/cert.pem -text -noout

# Test SSL connection
openssl s_client -connect localhost:{SSL_PORT}

# Check certificate chain
openssl verify -CAfile /path/to/ca.pem /path/to/cert.pem
```

### Mixed Content Warnings

**Cause:** HTTP resources loaded on HTTPS pages

**Solutions:**
- Update Odoo configuration for HTTPS
- Check Nginx SSL settings
- Update internal links to HTTPS

## Backup/Restore Issues

### Backup Fails

**Symptoms:** Backup script exits with error

**Check:**
```bash
cd instances/{instance_name}
docker-compose logs backup

# Manual backup test
docker-compose exec db pg_dump -U odoo_user odoo_db > test.sql
```

**Solutions:**
- Check disk space
- Verify database credentials
- Check backup directory permissions

### Restore Fails

**Symptoms:** Restore process fails

**Solutions:**
- Stop Odoo before restore
- Verify backup file integrity
- Check database permissions
- Clear existing data if needed

## Module/Addon Issues

### Module Not Loading

**Symptoms:** Module not appearing in Apps

**Solutions:**
```bash
# Check addon directory
ls -la instances/{instance_name}/addons/

# Update module list
docker-compose exec odoo odoo -c /etc/odoo/odoo.conf -u all --stop-after-init

# Check module dependencies
docker-compose exec odoo python3 -c "import module_name"
```

### Custom Module Errors

**Debug:**
```bash
# Check Odoo logs for module errors
docker-compose logs odoo | grep -i module_name

# Test module syntax
docker-compose exec odoo python3 -m py_compile addons/module_name/__init__.py
```

## System-Level Issues

### Docker Daemon Issues

**Symptoms:** Docker commands fail

**Solutions:**
```bash
# Restart Docker daemon
sudo systemctl restart docker

# Check Docker status
sudo systemctl status docker

# Clean up Docker system
docker system prune
```

### Kernel Parameter Issues

**Symptoms:** Container warnings about kernel parameters

**Check:**
```bash
sysctl fs.file-max
sysctl net.core.somaxconn
sysctl vm.max_map_count
```

**Fix:**
```bash
sudo sysctl -w fs.file-max=65536
sudo sysctl -w net.core.somaxconn=65536
sudo sysctl -w vm.max_map_count=262144
```

## Emergency Procedures

### Complete Service Restart
```bash
cd instances/{instance_name}
docker-compose down
docker-compose up -d
```

### Database Recovery
```bash
# Stop Odoo
docker-compose stop odoo

# Restore from backup
bash scripts/restore.sh /path/to/backup.tar.gz

# Start services
docker-compose up -d
```

### Log Collection for Support
```bash
# Collect all logs
cd instances/{instance_name}
docker-compose logs > debug.log 2>&1

# System information
uname -a > system.info
docker --version >> system.info
docker-compose --version >> system.info
```

## Getting Help

### Log Analysis
```bash
# Search for errors
docker-compose logs | grep -i error

# Recent logs
docker-compose logs --since 1h
```

### Health Checks
```bash
# Quick health check script
bash scripts/health-check.sh instances/{instance_name}
```

### Community Resources
- Odoo Official Documentation
- Docker Documentation
- PostgreSQL Documentation
- GitHub Issues