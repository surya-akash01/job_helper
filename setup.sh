#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${BLUE}=======================================${NC}"
echo -e "${BLUE}   🚀 Job Helper - One-Click Setup     ${NC}"
echo -e "${BLUE}=======================================${NC}"

# 1. Check Python
if ! command -v python3 &> /dev/null; then
    echo -e "${RED}❌ Python 3 is not installed.${NC}"
    exit 1
fi

# 2. Setup Virtual Environment
echo -e "\n${GREEN}[1/4] Setting up Python Environment...${NC}"
if [ ! -d "venv" ]; then
    python3 -m venv venv
    echo "   ✅ Virtual environment created."
else
    echo "   ✅ Virtual environment already exists."
fi

# Activate venv
source venv/bin/activate
echo "   ✅ Activated virtual environment."

# 3. Install Dependencies
echo -e "\n${GREEN}[2/4] Installing Python Dependencies...${NC}"
pip install -r requirements.txt
echo "   ✅ Installing Playwright browsers..."
playwright install chromium
echo "   ✅ Python setup complete."

# 3.1 Install Tectonic (PDF Generator)
echo -e "\n${GREEN}[2.5/4] Installing PDF Tools...${NC}"
if ! command -v tectonic &> /dev/null; then
    echo "   📦 Installing Tectonic..."
    if command -v brew &> /dev/null; then
        brew install tectonic
    else
        echo -e "${RED}⚠️  Homebrew not found. Tectonic installation skipped.${NC}"
        echo "   (PDF generation may fail. Install tectonic manually: https://tectonic-typesetting.github.io/)"
    fi
else
    echo "   ✅ Tectonic already installed."
fi

# 4. Setup Frontend
echo -e "\n${GREEN}[3/4] Setting up Dashboard (Frontend)...${NC}"
if command -v npm &> /dev/null; then
    cd ui/frontend
    if [ ! -d "node_modules" ]; then
        echo "   📦 Installing npm packages..."
        npm install
    else
        echo "   ✅ Frontend dependencies already installed."
    fi
    cd ../..
else
    echo -e "${RED}⚠️  Node.js not found. Dashboard setup skipped.${NC}"
    echo "   (You can install Node.js later to use the UI)"
fi

# 5. Configuration
echo -e "\n${GREEN}[4/4] Configuration Check...${NC}"
if [ ! -f ".env" ]; then
    echo "   ⚠️  .env file missing. Creating from example..."
    cp .env.example .env
    echo -e "   ${RED}👉 ACTION REQUIRED: Open .env and update CHROME_PATH!${NC}"
else
    echo "   ✅ .env file exists."
fi

echo -e "\n${BLUE}=======================================${NC}"
echo -e "${GREEN}   ✅ SETUP COMPLETE! ${NC}"
echo -e "${BLUE}=======================================${NC}"
echo -e "To start searching:"
echo -e "   1. Update .env with your Chrome path"
echo -e "   2. Run: ${GREEN}source venv/bin/activate && python3 scrapper/run_job_search.py${NC}"
echo -e "\nTo start the dashboard:"
echo -e "   1. Backend: ${GREEN}cd ui/backend && python3 main.py${NC}"
echo -e "   2. Frontend: ${GREEN}cd ui/frontend && npm run dev${NC}"
