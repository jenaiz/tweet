# Deployment Guide - Hetzner VPS

## 📋 Prerequisites

1. **Hetzner VPS** (recommended: CX21 or higher)
   - 2 vCPU
   - 4 GB RAM
   - 40 GB SSD
   - Ubuntu 22.04 LTS

2. **Domain Name** with DNS configured:
   - `yourdomain.com` → VPS IP
   - `www.yourdomain.com` → VPS IP
   - `api.yourdomain.com` → VPS IP

3. **SSH Access** to your VPS

## 🚀 Initial Setup

### 1. Connect to VPS
```bash
ssh root@your-vps-ip
```

### 2. Run Setup Script
```bash
# Clone repository
cd /opt
git clone https://github.com/yourusername/tweet.git
cd tweet/deploy

# Run setup
chmod +x setup.sh
sudo ./setup.sh
```

### 3. Switch to Deploy User
```bash
sudo su - deploy
cd /opt/tweet/deploy
```

### 4. Configure Environment
```bash
# Copy and edit environment file
cp .env.example .env
nano .env
```

Required variables:
- `DB_PASSWORD`: Strong database password
- `SECRET_KEY`: Random 32+ character string (generate with `openssl rand -hex 32`)
- `API_BASE_URL`: https://api.yourdomain.com
- `CORS_ORIGINS`: https://yourdomain.com,https://www.yourdomain.com
- OAuth credentials (if using Google/Apple login)

### 5. Update Domain in Nginx Config
```bash
# Edit nginx config
nano nginx/conf.d/default.conf

# Replace 'yourdomain.com' with your actual domain
```

### 6. Build Flutter Web
```bash
cd ../frontend
flutter build web --release
cd ../deploy
```

### 7. Obtain SSL Certificate
```bash
# Edit init-certbot.sh with your domain and email
nano init-certbot.sh

# Run certificate setup
chmod +x init-certbot.sh
./init-certbot.sh
```

### 8. Start Services
```bash
docker compose -f docker-compose.prod.yml up -d
```

### 9. Verify Deployment
```bash
# Check running containers
docker compose -f docker-compose.prod.yml ps

# Check logs
docker compose -f docker-compose.prod.yml logs -f

# Test endpoints
curl https://yourdomain.com
curl https://api.yourdomain.com/health
```

## 🔄 Updating Application

```bash
cd /opt/tweet/deploy
chmod +x deploy.sh
./deploy.sh
```

## 💾 Backup & Restore

### Create Backup
```bash
cd /opt/tweet/deploy
chmod +x backup.sh
./backup.sh
```

### Setup Automatic Backups
```bash
# Add to crontab
crontab -e

# Daily backup at 2 AM
0 2 * * * /opt/tweet/deploy/backup.sh >> /opt/tweet/backups/backup.log 2>&1
```

### Restore from Backup
```bash
# Restore database
gunzip -c /opt/tweet/backups/db_20260115_020000.sql.gz | \
docker compose -f docker-compose.prod.yml exec -T db psql -U postgres tweet_db

# Restore uploads
tar -xzf /opt/tweet/backups/uploads_20260115_020000.tar.gz -C /opt/tweet/deploy/
```

## 🔍 Monitoring & Logs

```bash
# View all logs
docker compose -f docker-compose.prod.yml logs -f

# View specific service logs
docker compose -f docker-compose.prod.yml logs -f backend
docker compose -f docker-compose.prod.yml logs -f nginx

# Check resource usage
docker stats

# Check disk space
df -h

# Check system resources
htop
```

## 🛠️ Useful Commands

```bash
# Restart all services
docker compose -f docker-compose.prod.yml restart

# Restart specific service
docker compose -f docker-compose.prod.yml restart backend

# Stop all services
docker compose -f docker-compose.prod.yml down

# Rebuild and restart
docker compose -f docker-compose.prod.yml up -d --build

# Access database
docker compose -f docker-compose.prod.yml exec db psql -U postgres tweet_db

# Run migrations
docker compose -f docker-compose.prod.yml exec backend alembic upgrade head

# Access backend shell
docker compose -f docker-compose.prod.yml exec backend /bin/bash
```

## 🔒 Security Checklist

- [x] Firewall configured (UFW)
- [x] Fail2Ban installed
- [x] SSL/HTTPS enabled
- [x] Strong database password
- [x] Strong SECRET_KEY
- [x] Docker containers isolated
- [x] Regular backups scheduled
- [ ] Set up monitoring (optional: Uptime Robot, Prometheus)
- [ ] Configure log rotation
- [ ] Set up email notifications for errors

## 📊 Cost Estimation (Hetzner)

- **CX21 VPS**: ~€5/month
  - 2 vCPU
  - 4 GB RAM
  - 40 GB SSD

- **CX31 VPS** (recommended for production): ~€10/month
  - 2 vCPU
  - 8 GB RAM
  - 80 GB SSD

- **CX41 VPS** (high traffic): ~€20/month
  - 4 vCPU
  - 16 GB RAM
  - 160 GB SSD

## 🚨 Troubleshooting

### Containers won't start
```bash
# Check logs
docker compose -f docker-compose.prod.yml logs

# Check if ports are in use
sudo lsof -i :80
sudo lsof -i :443
```

### Database connection errors
```bash
# Check database is healthy
docker compose -f docker-compose.prod.yml ps

# Check database logs
docker compose -f docker-compose.prod.yml logs db

# Verify .env DATABASE_URL
```

### SSL certificate issues
```bash
# Test certificate renewal
docker compose -f docker-compose.prod.yml run --rm certbot renew --dry-run

# Check certificate expiry
docker compose -f docker-compose.prod.yml run --rm certbot certificates
```

### 502 Bad Gateway
- Backend container not running
- Backend taking too long to start
- Check backend logs: `docker compose -f docker-compose.prod.yml logs backend`

## 📞 Support

For issues:
1. Check logs first
2. Review this documentation
3. Check GitHub issues
4. Contact: your-email@example.com
