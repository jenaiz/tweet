#!/bin/bash
set -e

BACKUP_DIR="/opt/tweet/backups"
DATE=$(date +%Y%m%d_%H%M%S)
RETENTION_DAYS=7

echo "📦 Creating backup..."

# Backup database
docker compose -f docker-compose.prod.yml exec -T db pg_dump -U postgres tweet_db | gzip > "$BACKUP_DIR/db_$DATE.sql.gz"

# Backup uploads
tar -czf "$BACKUP_DIR/uploads_$DATE.tar.gz" -C /opt/tweet/deploy uploads/

echo "✅ Backup created: $BACKUP_DIR/db_$DATE.sql.gz"
echo "✅ Backup created: $BACKUP_DIR/uploads_$DATE.tar.gz"

# Clean old backups
echo "🧹 Cleaning old backups (older than $RETENTION_DAYS days)..."
find "$BACKUP_DIR" -name "db_*.sql.gz" -mtime +$RETENTION_DAYS -delete
find "$BACKUP_DIR" -name "uploads_*.tar.gz" -mtime +$RETENTION_DAYS -delete

echo "✅ Backup complete!"
