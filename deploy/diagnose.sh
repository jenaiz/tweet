#!/bin/bash

# Tweet Clone - Diagnostic Tool
# Run this script when something goes wrong to collect diagnostic information

echo "🔍 Tweet Clone - Diagnostic Information"
echo "========================================"
echo "Generated at: $(date)"
echo ""

# System Information
echo "=== SYSTEM INFORMATION ==="
echo "OS: $(lsb_release -d 2>/dev/null | cut -f2 || echo 'Unknown')"
echo "Kernel: $(uname -r)"
echo "Hostname: $(hostname)"
echo "Uptime: $(uptime -p 2>/dev/null || uptime)"
echo ""

# Resource Usage
echo "=== RESOURCE USAGE ==="
echo "Memory:"
free -h
echo ""
echo "Disk Space:"
df -h | grep -E "Filesystem|/dev/"
echo ""
echo "CPU Load:"
uptime
echo ""

# Docker Status
echo "=== DOCKER STATUS ==="
if command -v docker &> /dev/null; then
    echo "Docker Version: $(docker --version)"
    echo "Docker Compose Version: $(docker compose version 2>/dev/null || echo 'Not installed')"
    echo ""
    echo "Docker Service Status:"
    systemctl status docker --no-pager -l | head -20 || echo "Cannot check systemctl"
    echo ""
else
    echo "❌ Docker not installed"
fi
echo ""

# Container Status
echo "=== CONTAINER STATUS ==="
if [ -f "docker-compose.prod.yml" ]; then
    echo "Running Containers:"
    docker compose -f docker-compose.prod.yml ps
    echo ""
    
    echo "Container Resource Usage:"
    docker stats --no-stream --format "table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.NetIO}}" || echo "Cannot get stats"
    echo ""
else
    echo "⚠️  docker-compose.prod.yml not found"
    echo "Current directory: $(pwd)"
fi
echo ""

# Container Logs
echo "=== RECENT CONTAINER LOGS ==="
if [ -f "docker-compose.prod.yml" ]; then
    echo "--- Backend Logs (last 30 lines) ---"
    docker compose -f docker-compose.prod.yml logs --tail=30 backend 2>/dev/null || echo "Cannot get backend logs"
    echo ""
    
    echo "--- Database Logs (last 20 lines) ---"
    docker compose -f docker-compose.prod.yml logs --tail=20 db 2>/dev/null || echo "Cannot get db logs"
    echo ""
    
    echo "--- Nginx Logs (last 20 lines) ---"
    docker compose -f docker-compose.prod.yml logs --tail=20 nginx 2>/dev/null || echo "Cannot get nginx logs"
    echo ""
fi

# Network Status
echo "=== NETWORK STATUS ==="
echo "Open Ports:"
ss -tlnp 2>/dev/null | grep -E ":80|:443|:8000|:5432" || netstat -tlnp 2>/dev/null | grep -E ":80|:443|:8000|:5432" || echo "Cannot check ports"
echo ""

echo "Firewall Status (UFW):"
ufw status 2>/dev/null || echo "UFW not available"
echo ""

# Database Connection
echo "=== DATABASE STATUS ==="
if [ -f "docker-compose.prod.yml" ]; then
    echo "Testing PostgreSQL connection:"
    docker compose -f docker-compose.prod.yml exec -T db pg_isready -U postgres 2>/dev/null && echo "✅ Database is ready" || echo "❌ Database not ready"
    echo ""
fi

# Application Health
echo "=== APPLICATION HEALTH ==="
echo "Testing endpoints:"

echo -n "Backend health (http://localhost/health): "
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost/health 2>/dev/null || echo "000")
if [ "$HTTP_CODE" = "200" ]; then
    echo "✅ OK (HTTP $HTTP_CODE)"
else
    echo "❌ Failed (HTTP $HTTP_CODE)"
fi

echo -n "Frontend (http://localhost): "
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost 2>/dev/null || echo "000")
if [ "$HTTP_CODE" = "200" ]; then
    echo "✅ OK (HTTP $HTTP_CODE)"
else
    echo "❌ Failed (HTTP $HTTP_CODE)"
fi
echo ""

# Environment Variables
echo "=== ENVIRONMENT CONFIGURATION ==="
if [ -f ".env" ]; then
    echo "✅ .env file exists"
    echo "Key variables set:"
    grep -E "^(DATABASE_URL|SECRET_KEY|API_BASE_URL|CORS_ORIGINS)=" .env | sed 's/=.*/=***REDACTED***/' || echo "Cannot read .env"
else
    echo "❌ .env file not found"
fi
echo ""

# SSL Certificates
echo "=== SSL CERTIFICATES ==="
if [ -d "certbot/conf/live" ]; then
    echo "Certificate directories:"
    ls -la certbot/conf/live/ 2>/dev/null || echo "Cannot list certificates"
    echo ""
    
    # Find first domain directory
    CERT_DIR=$(find certbot/conf/live -maxdepth 1 -type d | tail -1)
    if [ -n "$CERT_DIR" ] && [ "$CERT_DIR" != "certbot/conf/live" ]; then
        echo "Certificate details:"
        openssl x509 -in "$CERT_DIR/fullchain.pem" -noout -dates -subject 2>/dev/null || echo "Cannot read certificate"
    fi
else
    echo "⚠️  No SSL certificates found"
fi
echo ""

# Recent Logs
echo "=== SETUP/DEPLOY LOGS ==="
if [ -f "/var/log/tweet_setup.log" ]; then
    echo "Setup log (last 20 lines):"
    tail -20 /var/log/tweet_setup.log
else
    echo "⚠️  Setup log not found"
fi
echo ""

if [ -f "./deploy.log" ]; then
    echo "Deploy log (last 20 lines):"
    tail -20 ./deploy.log
else
    echo "⚠️  Deploy log not found"
fi
echo ""

# Git Status
echo "=== GIT STATUS ==="
if [ -d "/opt/tweet/.git" ]; then
    cd /opt/tweet 2>/dev/null || true
    echo "Current branch: $(git branch --show-current 2>/dev/null || echo 'Unknown')"
    echo "Current commit: $(git rev-parse --short HEAD 2>/dev/null || echo 'Unknown')"
    echo "Last commit: $(git log -1 --pretty=format:'%h - %s (%cr)' 2>/dev/null || echo 'Unknown')"
else
    echo "⚠️  Not a git repository"
fi
echo ""

# Summary
echo "=== DIAGNOSTIC SUMMARY ==="
echo "Report complete. Save this output and share it when reporting issues."
echo ""
echo "Common commands to investigate further:"
echo "  View all logs: docker compose -f docker-compose.prod.yml logs -f"
echo "  Restart services: docker compose -f docker-compose.prod.yml restart"
echo "  Check container status: docker compose -f docker-compose.prod.yml ps"
echo "  Access backend shell: docker compose -f docker-compose.prod.yml exec backend /bin/bash"
echo ""
echo "To save this report to a file, run:"
echo "  ./diagnose.sh > diagnostic-report-\$(date +%Y%m%d-%H%M%S).txt"
