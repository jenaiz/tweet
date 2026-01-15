#!/bin/bash
set -e

# Logging
LOG_FILE="./certbot-setup.log"
exec 1> >(tee -a "$LOG_FILE")
exec 2>&1

# Configuration
DOMAIN="yourdomain.com"
EMAIL="your-email@example.com"
STAGING=0  # Set to 1 for testing

echo "🔐 Let's Encrypt SSL Certificate Setup"
echo "======================================="
echo "Started at: $(date)"
echo "Log file: $LOG_FILE"
echo ""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Error handler
error_exit() {
    echo -e "${RED}❌ ERROR at line $1: $2${NC}"
    echo "Check log file: $LOG_FILE"
    exit 1
}

trap 'error_exit $LINENO "Command failed"' ERR

if [ ! -f ".env" ]; then
    echo -e "${RED}❌ Error: .env file not found${NC}"
    echo "Please create .env from .env.example first"
    echo "Current directory: $(pwd)"
    ls -la
    error_exit $LINENO ".env file missing"
fi

echo -e "${GREEN}✅ .env file found${NC}"
echo "Domain: $DOMAIN"
echo "Email: $EMAIL"
read -p "Is this correct? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Please edit this script with your domain and email"
    echo "Edit line 9-10 in: $0"
    exit 1
fi

# Create required directories
echo "[$(date +%H:%M:%S)] Creating required directories..."
mkdir -p certbot/conf || error_exit $LINENO "Failed to create certbot/conf"
mkdir -p certbot/www || error_exit $LINENO "Failed to create certbot/www"
mkdir -p nginx/conf.d || error_exit $LINENO "Failed to create nginx/conf.d"
echo "✅ Directories created"

# Create temporary nginx config for initial certificate
cat > nginx/conf.d/default.conf << 'EOF'
server {
    listen 80;
    server_name yourdomain.com www.yourdomain.com api.yourdomain.com;

    location /.well-known/acme-challenge/ {
        root /var/www/certbot;
    }

    location / {
        return 200 "OK\n";
        add_header Content-Type text/plain;
    }
}
EOF

# Replace domain in config
sed -i "s/yourdomain.com/$DOMAIN/g" nginx/conf.d/default.conf

# Start nginx temporarily
echo "[$(date +%H:%M:%S)] Starting temporary nginx container..."
docker compose -f docker-compose.prod.yml up -d nginx || error_exit $LINENO "Failed to start nginx"

# Wait for nginx
echo "[$(date +%H:%M:%S)] Waiting for nginx to be ready..."
sleep 5
echo "✅ Nginx started"

# Verify nginx is running
if docker compose -f docker-compose.prod.yml ps | grep nginx | grep Up > /dev/null; then
    echo "✅ Nginx container is running"
else
    echo -e "${RED}❌ Nginx container not running${NC}"
    docker compose -f docker-compose.prod.yml logs nginx
    error_exit $LINENO "Nginx failed to start"
fi

# Request certificate
echo "[$(date +%H:%M:%S)] Requesting SSL certificate..."
if [ $STAGING != "0" ]; then
    echo -e "${YELLOW}⚠️  Using staging environment (for testing)${NC}"
    STAGING_ARG="--staging"
else
    echo "Using production Let's Encrypt"
    STAGING_ARG=""
fi

echo "Domains to certify:"
echo "  - $DOMAIN"
echo "  - www.$DOMAIN"
echo "  - api.$DOMAIN"
echo ""

docker compose -f docker-compose.prod.yml run --rm certbot certonly \
    --webroot \
    --webroot-path=/var/www/certbot \
    --email $EMAIL \
    --agree-tos \
    --no-eff-email \
    $STAGING_ARG \
    -d $DOMAIN \
    -d www.$DOMAIN \
    -d api.$DOMAIN || {
        echo -e "${RED}❌ Certificate request failed${NC}"
        echo "Common issues:"
        echo "  1. DNS not configured correctly"
        echo "  2. Firewall blocking port 80"
        echo "  3. Domain not pointing to this server"
        echo ""
        echo "Checking DNS:"
        nslookup $DOMAIN || echo "DNS lookup failed"
        echo ""
        echo "Nginx logs:"
        docker compose -f docker-compose.prod.yml logs nginx | tail -20
        error_exit $LINENO "Certificate request failed"
    }

echo "✅ Certificate obtained successfully!"

# Stop temporary nginx
echo "[$(date +%H:%M:%S)] Stopping temporary nginx..."
docker compose -f docker-compose.prod.yml down || error_exit $LINENO "Failed to stop containers"
echo "✅ Temporary nginx stopped"

# Replace with full nginx config
echo "[$(date +%H:%M:%S)] Updating nginx configuration..."
if [ -f "nginx/conf.d/default.conf.full" ]; then
    cp nginx/conf.d/default.conf.full nginx/conf.d/default.conf
    sed -i "s/yourdomain.com/$DOMAIN/g" nginx/conf.d/default.conf
    echo "✅ Nginx config updated"
else
    echo -e "${YELLOW}⚠️  default.conf.full not found, keeping current config${NC}"
fi

# Verify certificates exist
echo "[$(date +%H:%M:%S)] Verifying certificates..."
if [ -d "certbot/conf/live/$DOMAIN" ]; then
    echo "✅ Certificates found:"
    ls -la certbot/conf/live/$DOMAIN/
else
    echo -e "${RED}❌ Certificate directory not found${NC}"
    error_exit $LINENO "Certificates not properly created"
fi

echo ""
echo -e "${GREEN}✅ SSL Certificate obtained successfully!${NC}"
echo "Completed at: $(date)"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo "1. Start full stack with:"
echo "   docker compose -f docker-compose.prod.yml up -d"
echo "2. Check logs with:"
echo "   docker compose -f docker-compose.prod.yml logs -f"
echo "3. Test your site:"
echo "   https://$DOMAIN"
echo "   https://api.$DOMAIN/health"
