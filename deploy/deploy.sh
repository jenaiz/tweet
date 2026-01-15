#!/bin/bash
set -e

# Logging
LOG_FILE="./deploy.log"
exec 1> >(tee -a "$LOG_FILE")
exec 2>&1

echo "🚀 Deploying Tweet Clone"
echo "========================"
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
    echo ""
    echo "Current state:"
    docker compose -f docker-compose.prod.yml ps
    exit 1
}

trap 'error_exit $LINENO "Command failed"' ERR

# Load environment variables
if [ ! -f ".env" ]; then
    echo -e "${RED}❌ Error: .env file not found${NC}"
    echo "Current directory: $(pwd)"
    ls -la
    error_exit $LINENO ".env file missing"
fi

echo -e "${GREEN}✅ Loading environment variables${NC}"
source .env || error_exit $LINENO "Failed to load .env"
echo "API_BASE_URL: ${API_BASE_URL:-not set}"
echo "CORS_ORIGINS: ${CORS_ORIGINS:-not set}"

# Pull latest code
echo "📥 Pulling latest code..."
cd /opt/tweet || error_exit $LINENO "Failed to cd to /opt/tweet"
echo "Current branch: $(git branch --show-current)"
echo "Current commit: $(git rev-parse --short HEAD)"
echo "[$(date +%H:%M:%S)] Running git pull..."
git pull origin main || error_exit $LINENO "Git pull failed"
echo "New commit: $(git rev-parse --short HEAD)"
echo "✅ Code updated"

# Build Flutter web
echo "🔨 Building Flutter web..."
cd frontend || error_exit $LINENO "Frontend directory not found"
if command -v flutter &> /dev/null; then
    echo "[$(date +%H:%M:%S)] Flutter found: $(flutter --version | head -1)"
    echo "Running flutter pub get..."
    flutter pub get || error_exit $LINENO "Flutter pub get failed"
    echo "Running flutter build web --release (this may take 5-10 minutes)..."
    flutter build web --release || error_exit $LINENO "Flutter build failed"
    echo "✅ Flutter web built successfully"
    echo "Build output:"
    ls -lh build/web/ | head -10
else
    echo -e "${YELLOW}⚠️  Flutter not found, skipping build${NC}"
    echo "Make sure Flutter web was built manually before deploying"
    if [ ! -d "build/web" ]; then
        error_exit $LINENO "build/web directory not found and Flutter not available"
    fi
    echo "Using existing build/web directory"
fi
cd .. || error_exit $LINENO "Failed to cd back"

# Build and restart containers
echo "🐳 Building and restarting Docker containers..."
cd deploy || error_exit $LINENO "Deploy directory not found"

echo "[$(date +%H:%M:%S)] Stopping existing containers..."
docker compose -f docker-compose.prod.yml down || echo "No containers to stop"

echo "[$(date +%H:%M:%S)] Building backend image (this may take 5-10 minutes)..."
docker compose -f docker-compose.prod.yml build --no-cache backend || error_exit $LINENO "Docker build failed"

echo "[$(date +%H:%M:%S)] Starting all containers..."
docker compose -f docker-compose.prod.yml up -d || error_exit $LINENO "Failed to start containers"

echo "[$(date +%H:%M:%S)] Waiting for containers to be healthy..."
sleep 10

echo "Container status:"
docker compose -f docker-compose.prod.yml ps

echo "✅ Containers started"

# Run database migrations
echo "🗄️  Running database migrations..."
echo "[$(date +%H:%M:%S)] Checking database connection..."
docker compose -f docker-compose.prod.yml exec -T db pg_isready -U postgres || {
    echo -e "${RED}❌ Database not ready${NC}"
    echo "Database logs:"
    docker compose -f docker-compose.prod.yml logs db | tail -20
    error_exit $LINENO "Database connection failed"
}

echo "[$(date +%H:%M:%S)] Running alembic migrations..."
docker compose -f docker-compose.prod.yml exec -T backend alembic upgrade head || {
    echo -e "${RED}❌ Migration failed${NC}"
    echo "Backend logs:"
    docker compose -f docker-compose.prod.yml logs backend | tail -30
    error_exit $LINENO "Migration failed"
}
echo "✅ Migrations completed"

# Health check
echo "🏥 Performing health check..."
echo "[$(date +%H:%M:%S)] Waiting for application to start..."
sleep 10

echo "[$(date +%H:%M:%S)] Testing health endpoint..."
for i in {1..5}; do
    HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost/health 2>/dev/null || echo "000")
    echo "Attempt $i/5: HTTP $HTTP_CODE"
    
    if [ "$HTTP_CODE" = "200" ]; then
        echo -e "${GREEN}✅ Deployment successful!${NC}"
        echo "Application is healthy"
        break
    fi
    
    if [ $i -eq 5 ]; then
        echo -e "${RED}❌ Health check failed (HTTP $HTTP_CODE)${NC}"
        echo ""
        echo "Diagnosis:"
        echo "1. Container status:"
        docker compose -f docker-compose.prod.yml ps
        echo ""
        echo "2. Backend logs:"
        docker compose -f docker-compose.prod.yml logs backend | tail -50
        echo ""
        echo "3. Nginx logs:"
        docker compose -f docker-compose.prod.yml logs nginx | tail -30
        error_exit $LINENO "Health check failed"
    fi
    
    sleep 5
done

# Clean up old images
echo "🧹 Cleaning up..."
echo "[$(date +%H:%M:%S)] Removing unused Docker images..."
docker image prune -f || echo "No images to prune"

echo ""
echo -e "${GREEN}✅ Deployment completed successfully!${NC}"
echo "Completed at: $(date)"
echo "Total time: $SECONDS seconds"
echo ""
echo "Application URLs:"
echo "  Frontend: https://${DOMAIN:-yourdomain.com}"
echo "  API: https://api.${DOMAIN:-yourdomain.com}"
echo "  API Docs: https://api.${DOMAIN:-yourdomain.com}/docs"
echo "  Health: https://api.${DOMAIN:-yourdomain.com}/health"
echo ""
echo "Useful commands:"
echo "  View logs: docker compose -f docker-compose.prod.yml logs -f"
echo "  Check status: docker compose -f docker-compose.prod.yml ps"
echo "  Restart: docker compose -f docker-compose.prod.yml restart"
