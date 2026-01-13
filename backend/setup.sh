#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${BLUE}🚀 Twitter Clone Backend - Setup Script${NC}\n"

# Check Python version
echo -e "${BLUE}Checking Python version...${NC}"
python_version=$(python3 --version 2>&1 | awk '{print $2}')
required_version="3.11"

if [ "$(printf '%s\n' "$required_version" "$python_version" | sort -V | head -n1)" != "$required_version" ]; then 
    echo -e "${RED}❌ Python 3.11+ required. Current: $python_version${NC}"
    exit 1
fi
echo -e "${GREEN}✅ Python $python_version${NC}\n"

# Check if PostgreSQL is running
echo -e "${BLUE}Checking PostgreSQL...${NC}"
if ! pg_isready > /dev/null 2>&1; then
    echo -e "${RED}❌ PostgreSQL is not running${NC}"
    echo "Start it with: brew services start postgresql (macOS) or sudo service postgresql start (Linux)"
    exit 1
fi
echo -e "${GREEN}✅ PostgreSQL is running${NC}\n"

# Create virtual environment
echo -e "${BLUE}Creating virtual environment...${NC}"
if [ ! -d "venv" ]; then
    python3 -m venv venv
    echo -e "${GREEN}✅ Virtual environment created${NC}\n"
else
    echo -e "${GREEN}✅ Virtual environment already exists${NC}\n"
fi

# Activate virtual environment
echo -e "${BLUE}Activating virtual environment...${NC}"
source venv/bin/activate

# Install dependencies
echo -e "${BLUE}Installing dependencies...${NC}"
pip install --upgrade pip
pip install -r requirements.txt
echo -e "${GREEN}✅ Dependencies installed${NC}\n"

# Create .env file if it doesn't exist
if [ ! -f ".env" ]; then
    echo -e "${BLUE}Creating .env file from template...${NC}"
    cp .env.example .env
    echo -e "${GREEN}✅ .env file created${NC}"
    echo -e "${RED}⚠️  Please edit .env with your configuration${NC}\n"
else
    echo -e "${GREEN}✅ .env file already exists${NC}\n"
fi

# Create database
echo -e "${BLUE}Creating database...${NC}"
db_name="tweet_db"
if psql -lqt | cut -d \| -f 1 | grep -qw $db_name; then
    echo -e "${GREEN}✅ Database '$db_name' already exists${NC}\n"
else
    createdb $db_name
    echo -e "${GREEN}✅ Database '$db_name' created${NC}\n"
fi

# Run migrations
echo -e "${BLUE}Running database migrations...${NC}"
alembic upgrade head
echo -e "${GREEN}✅ Migrations completed${NC}\n"

echo -e "${GREEN}🎉 Setup completed!${NC}\n"
echo -e "${BLUE}To start the server:${NC}"
echo -e "  1. Activate virtual environment: ${GREEN}source venv/bin/activate${NC}"
echo -e "  2. Start server: ${GREEN}uvicorn app.main:app --reload${NC}"
echo -e "  3. Open docs: ${GREEN}http://localhost:8000/docs${NC}\n"
