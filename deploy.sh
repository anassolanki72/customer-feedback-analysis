#!/bin/bash

set -e

echo "🚀 Starting Feedback Analysis System Deployment..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo -e "${RED}❌ Docker is not installed. Please install Docker first.${NC}"
    exit 1
fi

# Check if Docker Compose is installed
if ! command -v docker-compose &> /dev/null; then
    echo -e "${RED}❌ Docker Compose is not installed. Please install Docker Compose first.${NC}"
    exit 1
fi

# Create necessary directories
echo -e "${YELLOW}📁 Creating directories...${NC}"
mkdir -p data logs

# Check if .env.production exists
if [ ! -f .env.production ]; then
    echo -e "${YELLOW}⚠️  .env.production not found. Creating from template...${NC}"
    cp .env.example .env.production 2>/dev/null || echo "LOG_LEVEL=INFO" > .env.production
fi

# Build Docker image
echo -e "${YELLOW}🔨 Building Docker image...${NC}"
docker-compose build

# Start services
echo -e "${YELLOW}🚀 Starting services...${NC}"
docker-compose up -d

# Wait for service to be healthy
echo -e "${YELLOW}⏳ Waiting for service to be healthy...${NC}"
max_attempts=30
attempt=0
while [ $attempt -lt $max_attempts ]; do
    if docker-compose exec -T feedback-analysis curl -f http://localhost:8501/_stcore/health &> /dev/null; then
        echo -e "${GREEN}✅ Service is healthy!${NC}"
        break
    fi
    attempt=$((attempt + 1))
    echo "Attempt $attempt/$max_attempts..."
    sleep 2
done

if [ $attempt -eq $max_attempts ]; then
    echo -e "${RED}❌ Service failed to become healthy${NC}"
    docker-compose logs feedback-analysis
    exit 1
fi

# Display service information
echo -e "${GREEN}✅ Deployment successful!${NC}"
echo ""
echo -e "${GREEN}📊 Service Information:${NC}"
echo "  URL: http://localhost:8501"
echo "  Nginx Proxy: http://localhost:80"
echo ""
echo -e "${GREEN}📝 Useful Commands:${NC}"
echo "  View logs: docker-compose logs -f feedback-analysis"
echo "  Stop services: docker-compose down"
echo "  Restart services: docker-compose restart"
echo "  Access shell: docker-compose exec feedback-analysis bash"
echo ""
