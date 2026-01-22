# SSL/TLS Setup Guide

Complete guide for configuring SSL/TLS certificates with Odoo Docker deployments.

## Certificate Options

### 1. Let's Encrypt (Recommended)

**Automatic SSL with Certbot:**

```bash
# Install Certbot
sudo apt update
sudo apt install certbot

# Stop Nginx temporarily
cd instances/{instance_name}
docker-compose stop nginx

# Generate certificate
sudo certbot certonly --standalone -d yourdomain.com

# Copy certificates to instance
sudo cp /etc/letsencrypt/live/yourdomain.com/fullchain.pem nginx/ssl/
sudo cp /etc/letsencrypt/live/yourdomain.com/privkey.pem nginx/ssl/

# Set proper permissions
sudo chown 101:101 nginx/ssl/*.pem
```

### 2. Self-Signed Certificates

**For testing/development:**

```bash
# Generate self-signed certificate
openssl req -x509 -newkey rsa:4096 -keyout nginx/ssl/privkey.pem -out nginx/ssl/fullchain.pem -days 365 -nodes -subj "/CN=localhost"

# Set permissions
sudo chown 101:101 nginx/ssl/*.pem
```

### 3. Commercial Certificates

**Place certificate files in `nginx/ssl/`:**
- `fullchain.pem` - Full certificate chain
- `privkey.pem` - Private key

## Nginx SSL Configuration

### Enable SSL in Nginx Config

Edit `nginx/conf.d/odoo.conf`:

```nginx
# Uncomment and modify the HTTPS server block
server {
    listen 443 ssl http2;
    server_name yourdomain.com;

    ssl_certificate /etc/nginx/ssl/fullchain.pem;
    ssl_certificate_key /etc/nginx/ssl/privkey.pem;

    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers ECDHE-RSA-AES128-GCM-SHA256:ECDHE-RSA-AES256-GCM-SHA384;
    ssl_prefer_server_ciphers off;

    # HSTS
    add_header Strict-Transport-Security "max-age=63072000; includeSubDomains; preload" always;

    # Include main location blocks...
}
```

### Redirect HTTP to HTTPS

Add to the HTTP server block:

```nginx
server {
    listen 80;
    server_name yourdomain.com;
    return 301 https://$host$request_uri;
}
```

## Odoo SSL Configuration

### Update Odoo Configuration

Edit `.env` file:

```bash
# Enable proxy mode
ODOO_PROXY_MODE=true

# Set proper headers
ODOO_PROXY_HTTPS=true
```

### Update odoo.conf

Ensure these settings in `etc/odoo.conf`:

```ini
proxy_mode = True
proxy_https = True
```

## Certificate Management

### Let's Encrypt Auto-Renewal

**Create renewal script:**

```bash
#!/bin/bash
# /etc/letsencrypt/renewal-hooks/deploy/odoo-renewal.sh

cd /path/to/odoo/instance
docker-compose stop nginx

cp /etc/letsencrypt/live/yourdomain.com/fullchain.pem nginx/ssl/
cp /etc/letsencrypt/live/yourdomain.com/privkey.pem nginx/ssl/
chown 101:101 nginx/ssl/*.pem

docker-compose start nginx
```

**Set up cron job:**

```bash
# Test renewal
sudo certbot renew --dry-run

# Add to crontab
sudo crontab -e
# Add: 0 12 * * * /usr/bin/certbot renew --quiet
```

### Certificate Monitoring

**Check certificate expiry:**

```bash
# Check expiry date
openssl x509 -in nginx/ssl/fullchain.pem -text -noout | grep "Not After"

# Set up monitoring alert (example with nagios/check_ssl_cert)
check_ssl_cert -H yourdomain.com -p 443 -w 30 -c 7
```

## Security Best Practices

### SSL/TLS Configuration

**Strong cipher suites:**
```nginx
ssl_protocols TLSv1.2 TLSv1.3;
ssl_ciphers ECDHE-RSA-AES128-GCM-SHA256:ECDHE-RSA-AES256-GCM-SHA384:ECDHE-RSA-AES128-SHA256;
ssl_prefer_server_ciphers off;
```

**Enable HSTS:**
```nginx
add_header Strict-Transport-Security "max-age=63072000; includeSubDomains; preload" always;
```

### OCSP Stapling

```nginx
ssl_stapling on;
ssl_stapling_verify on;
resolver 8.8.8.8 8.8.4.4 valid=300s;
resolver_timeout 5s;
```

### SSL Session Caching

```nginx
ssl_session_cache shared:SSL:10m;
ssl_session_timeout 10m;
```

## Troubleshooting SSL

### Certificate Errors

**Check certificate validity:**
```bash
openssl verify -CAfile /etc/ssl/certs/ca-certificates.crt nginx/ssl/fullchain.pem
```

**Test SSL connection:**
```bash
openssl s_client -connect localhost:443 -servername yourdomain.com
```

### Mixed Content Issues

**Force HTTPS in Odoo:**
- Set `web.base.url` to `https://yourdomain.com`
- Configure Odoo for proxy mode

### Browser Warnings

**Common causes:**
- Self-signed certificates (expected for testing)
- Expired certificates
- Certificate name mismatch
- Incomplete certificate chain

### Nginx SSL Test

**Test configuration:**
```bash
cd instances/{instance_name}
docker-compose exec nginx nginx -t
```

**Check SSL configuration:**
```bash
# Test SSL labs
curl -s https://www.ssllabs.com/ssltest/analyze.html?d=yourdomain.com

# Local SSL test
openssl s_client -connect localhost:443 -tls1_2
```

## Advanced Configuration

### Multiple Domains

```nginx
server {
    listen 443 ssl http2;
    server_name domain1.com domain2.com;

    ssl_certificate /etc/nginx/ssl/domain1.pem;
    ssl_certificate_key /etc/nginx/ssl/domain1.key;

    # Configuration...
}

server {
    listen 443 ssl http2;
    server_name subdomain.domain.com;

    ssl_certificate /etc/nginx/ssl/subdomain.pem;
    ssl_certificate_key /etc/nginx/ssl/subdomain.key;

    # Configuration...
}
```

### Wildcard Certificates

```nginx
ssl_certificate /etc/nginx/ssl/wildcard.domain.com.pem;
ssl_certificate_key /etc/nginx/ssl/wildcard.domain.com.key;
```

### Client Certificate Authentication

```nginx
ssl_verify_client on;
ssl_client_certificate /etc/nginx/ssl/ca.pem;
```

## Performance Optimization

### SSL Session Reuse

```nginx
ssl_session_cache shared:SSL:10m;
ssl_session_timeout 10m;
ssl_session_tickets off;
```

### OCSP Stapling

```nginx
ssl_stapling on;
ssl_stapling_verify on;
resolver 8.8.8.8 8.8.4.4 valid=300s;
```

### SSL Buffer Size

```nginx
ssl_buffer_size 4k;
```

## Monitoring

### SSL Certificate Expiry

**Script to check expiry:**

```bash
#!/bin/bash
CERT_FILE="nginx/ssl/fullchain.pem"
DAYS_WARNING=30

if [ ! -f "$CERT_FILE" ]; then
    echo "Certificate file not found"
    exit 1
fi

EXPIRY_DATE=$(openssl x509 -in "$CERT_FILE" -text -noout | grep "Not After" | cut -d: -f2-)
EXPIRY_EPOCH=$(date -d "$EXPIRY_DATE" +%s)
NOW_EPOCH=$(date +%s)
DAYS_LEFT=$(( ($EXPIRY_EPOCH - $NOW_EPOCH) / 86400 ))

if [ $DAYS_LEFT -lt $DAYS_WARNING ]; then
    echo "WARNING: Certificate expires in $DAYS_LEFT days"
    exit 1
else
    echo "Certificate valid for $DAYS_LEFT days"
fi
```

### SSL/TLS Handshake Monitoring

**Monitor SSL connections:**
```bash
# Check SSL handshake time
curl -w "@curl-format.txt" -o /dev/null -s https://yourdomain.com

# curl-format.txt:
# %{time_connect}\n
```

## Migration from HTTP to HTTPS

### Step-by-Step Migration

1. **Obtain SSL certificate**
2. **Configure Nginx for SSL**
3. **Test SSL configuration**
4. **Update Odoo configuration**
5. **Enable HTTP to HTTPS redirect**
6. **Update DNS if needed**
7. **Monitor and verify**

### Rollback Plan

**If SSL issues occur:**
```bash
# Disable HTTPS redirect
# Comment out redirect in nginx config

# Revert to HTTP only
# Comment out SSL server block

# Restart services
docker-compose restart nginx
```