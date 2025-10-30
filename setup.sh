#!/bin/bash

set -e

echo "🔧 Setting up Feedback Analysis System..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Check Python version
PYTHON_VERSION=$(python3 --version 2>&1 | awk '{print $2}')
REQUIRED_VERSION="3.13"

echo "Checking Python version..."
if [[ ! $PYTHON_VERSION == $REQUIRED_VERSION* ]]; then
    echo -e "${YELLOW}⚠️  Python $REQUIRED_VERSION.x recommended (found $PYTHON_VERSION)${NC}"
fi

# Create virtual environment
echo -e "${YELLOW}📦 Creating virtual environment...${NC}"
python3 -m venv venv

# Activate virtual environment
echo -e "${YELLOW}🔌 Activating virtual environment...${NC}"
source venv/bin/activate

# Upgrade pip
echo -e "${YELLOW}⬆️  Upgrading pip...${NC}"
pip install --upgrade pip setuptools wheel

# Install dependencies
echo -e "${YELLOW}📥 Installing dependencies...${NC}"
pip install -r requirements.txt

# Create necessary directories
echo -e "${YELLOW}📁 Creating directories...${NC}"
mkdir -p data logs models

# Create .env file if it doesn't exist
if [ ! -f .env ]; then
    echo -e "${YELLOW}📝 Creating .env file...${NC}"
    cat > .env << EOF
LOG_LEVEL=INFO
MODEL_CACHE_DIR=./models
DATA_DIR=./data
LOGS_DIR=./logs
BATCH_SIZE=32
MAX_WORKERS=4
EOF
fi

echo -e "${GREEN}✅ Setup complete!${NC}"
echo ""
echo -e "${GREEN}📝 Next steps:${NC}"
echo "  1. Activate virtual environment: source venv/bin/activate"
echo "  2. Generate data: python scripts/data_generator.py"
echo "  3. Run pipeline: python scripts/run_pipeline.py"
echo "  4. Start app: streamlit run app_enhanced.py"
echo ""
