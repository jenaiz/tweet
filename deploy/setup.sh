#!/bin/bash
set -e

# Logging configuration
LOG_FILE="/var/log/tweet_setup.log"
exec 1> >(tee -a "$LOG_FILE")
exec 2>&1

echo "🚀 Tweet Clone - Hetzner VPS Setup Script"
echo "=========================================="
echo "Started at: $(date)"
echo "Log file: $LOG_FILE"
echo ""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Error handler
error_exit() {
    echo -e "${RED}❌ ERROR at line $1: $2${NC}"
    echo "System info:"
    uname -a
    echo "Disk space:"
    df -h
    echo "Memory:"
    free -h
    echo ""
    echo -e "${YELLOW}Please report this error with the log file: $LOG_FILE${NC}"
    exit 1
}

trap 'error_exit $LINENO "Command failed"' ERR

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo -e "${RED}Please run as root (use sudo)${NC}"
    exit 1
fi

echo "Running as: $(whoami)"
echo "OS: $(lsb_release -d | cut -f2)"
echo "Kernel: $(uname -r)"
echo ""

echo -e "${GREEN}Step 1: System Update${NC}"
echo "[$(date +%H:%M:%S)] Updating package lists..."
apt-get update -qq || error_exit $LINENO "Failed to update package lists"
echo "[$(date +%H:%M:%S)] Upgrading packages..."
apt-get upgrade -y -qq || error_exit $LINENO "Failed to upgrade packages"
echo "✅ System updated successfully"

echo -e "${GREEN}Step 2: Installing Dependencies${NC}"
echo "[$(date +%H:%M:%S)] Installing essential packages..."
apt-get install -y \
    curl \
    git \
    ufw \
    fail2ban \
    htop \
    vim \
    wget \
    ca-certificates \
    gnupg \
    lsb-release || error_exit $LINENO "Failed to install dependencies"
echo "✅ Dependencies installed successfully"
echo "Installed versions:"
echo "  Git: $(git --version)"
echo "  Curl: $(curl --version | head -1)"

echo -e "${GREEN}Step 3: Installing Docker${NC}"
echo "[$(date +%H:%M:%S)] Removing old Docker versions (if any)..."
apt-get remove -y docker docker-engine docker.io containerd runc 2>/dev/null || echo "No old Docker versions found"

# Add Docker's official GPG key
echo "[$(date +%H:%M:%S)] Adding Docker GPG key..."
install -m 0755 -d /etc/apt/keyrings || error_exit $LINENO "Failed to create keyrings directory"
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg || error_exit $LINENO "Failed to download Docker GPG key"
chmod a+r /etc/apt/keyrings/docker.gpg
echo "✅ Docker GPG key added"

# Add Docker repository
echo "[$(date +%H:%M:%S)] Adding Docker repository..."
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null || error_exit $LINENO "Failed to add Docker repository"
echo "✅ Docker repository added"

# Install Docker
echo "[$(date +%H:%M:%S)] Installing Docker packages (this may take a few minutes)..."
apt-get update -qq || error_exit $LINENO "Failed to update after adding Docker repo"
apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin || error_exit $LINENO "Failed to install Docker packages"
echo "✅ Docker packages installed"

# Start Docker
echo "[$(date +%H:%M:%S)] Starting Docker service..."
systemctl enable docker || error_exit $LINENO "Failed to enable Docker service"
systemctl start docker || error_exit $LINENO "Failed to start Docker service"
sleep 2
echo "✅ Docker service started"

echo -e "${GREEN}Step 4: Configuring Firewall (UFW)${NC}"
echo "[$(date +%H:%M:%S)] Configuring firewall rules..."
ufw --force reset
ufw default deny incoming
ufw default allow outgoing
ufw allow ssh || error_exit $LINENO "Failed to allow SSH"
ufw allow 80/tcp || error_exit $LINENO "Failed to allow HTTP"
ufw allow 443/tcp || error_exit $LINENO "Failed to allow HTTPS"
echo "y" | ufw enable || error_exit $LINENO "Failed to enable firewall"
echo "✅ Firewall configured"
echo "Active rules:"
ufw status numbered

echo -e "${GREEN}Step 5: Configuring Fail2Ban${NC}"
echo "[$(date +%H:%M:%S)] Setting up Fail2Ban..."
cp /etc/fail2ban/jail.conf /etc/fail2ban/jail.local || error_exit $LINENO "Failed to copy Fail2Ban config"
systemctl enable fail2ban || error_exit $LINENO "Failed to enable Fail2Ban"
systemctl start fail2ban || error_exit $LINENO "Failed to start Fail2Ban"
sleep 1
echo "✅ Fail2Ban configured and started"

echo -e "${GREEN}Step 6: Creating Deploy User${NC}"
echo "[$(date +%H:%M:%S)] Setting up deploy user..."
if id "deploy" &>/dev/null; then
    echo "User 'deploy' already exists"
    echo "Groups: $(groups deploy)"
else
    useradd -m -s /bin/bash deploy || error_exit $LINENO "Failed to create deploy user"
    usermod -aG docker deploy || error_exit $LINENO "Failed to add deploy to docker group"
    echo "deploy ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers.d/deploy || error_exit $LINENO "Failed to configure sudo for deploy"
    chmod 0440 /etc/sudoers.d/deploy
    echo "✅ Deploy user created"
    echo "User info: $(id deploy)"
fi

echo -e "${GREEN}Step 7: Creating Directory Structure${NC}"
echo "[$(date +%H:%M:%S)] Creating directories..."
mkdir -p /opt/tweet/{deploy,backups,uploads} || error_exit $LINENO "Failed to create directories"
chown -R deploy:deploy /opt/tweet || error_exit $LINENO "Failed to set permissions"
echo "✅ Directory structure created"
ls -la /opt/ | grep tweet

echo -e "${GREEN}Step 8: Verifying Docker Installation${NC}"
echo "[$(date +%H:%M:%S)] Verifying Docker..."
if docker --version > /dev/null 2>&1; then
    echo "✅ Docker installed: $(docker --version)"
    docker info | grep -E "Server Version|Storage Driver|Cgroup Driver" || true
else
    echo -e "${RED}❌ Docker installation failed${NC}"
    error_exit $LINENO "Docker not working"
fi

echo "[$(date +%H:%M:%S)] Verifying Docker Compose..."
if docker compose version > /dev/null 2>&1; then
    echo "✅ Docker Compose installed: $(docker compose version)"
else
    echo -e "${RED}❌ Docker Compose installation failed${NC}"
    error_exit $LINENO "Docker Compose not working"
fi

# Test Docker with hello-world
echo "[$(date +%H:%M:%S)] Testing Docker with hello-world..."
if docker run --rm hello-world > /dev/null 2>&1; then
    echo "✅ Docker is working correctly"
else
    echo -e "${YELLOW}⚠️  Docker test failed, but continuing...${NC}"
fi

# Create alias for deploy user
echo "[$(date +%H:%M:%S)] Configuring bash for deploy user..."
echo 'alias docker-compose="docker compose"' >> /home/deploy/.bashrc
echo 'export PATH="/opt/flutter/bin:$PATH"' >> /home/deploy/.bashrc
echo "✅ Bash configuration updated"

echo -e "${GREEN}Step 9: Installing Flutter (optional but recommended)${NC}"
if [ ! -d "/opt/flutter" ]; then
    echo "[$(date +%H:%M:%S)] Cloning Flutter repository (this may take 5-10 minutes)..."
    cd /opt
    git clone https://github.com/flutter/flutter.git -b stable --depth 1 || {
        echo -e "${YELLOW}⚠️  Flutter installation failed, but continuing...${NC}"
        echo "You can install Flutter later manually"
    }
    if [ -d "/opt/flutter" ]; then
        chown -R deploy:deploy /opt/flutter
        echo "[$(date +%H:%M:%S)] Running flutter doctor..."
        /opt/flutter/bin/flutter doctor || echo "Flutter doctor warnings (can be ignored for server deployment)"
        echo "✅ Flutter installed"
    fi
else
    echo "Flutter already installed at /opt/flutter"
    /opt/flutter/bin/flutter --version || echo "Flutter exists but may need update"
fi

echo ""
echo -e "${GREEN}✅ Setup Complete!${NC}"
echo "Completed at: $(date)"
echo "Total execution time: $SECONDS seconds"
echo ""
echo -e "${YELLOW}Next Steps:${NC}"
echo "1. Set up SSH keys for 'deploy' user"
echo "2. Clone your repository to /opt/tweet"
echo "3. Configure .env file"
echo "4. Run: sudo -u deploy bash /opt/tweet/deploy/init-certbot.sh"
echo "5. Run: cd /opt/tweet/deploy && docker compose -f docker-compose.prod.yml up -d"
echo ""
echo -e "${YELLOW}Useful Commands:${NC}"
echo "  Switch to deploy user: sudo su - deploy"
echo "  Check firewall: sudo ufw status"
echo "  Check Docker: docker ps"
echo ""
