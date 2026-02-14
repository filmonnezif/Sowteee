#!/usr/bin/env bash
set -euo pipefail

# Color codes
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo -e "${BLUE}🚀 Starting Sowtee Backend${NC}"
echo ""

# Check Python
if ! command -v python3 &> /dev/null; then
  echo -e "${RED}✗ Python3 is not installed${NC}"
  exit 1
fi

cd "$SCRIPT_DIR/backend"

# Create venv if needed
if [ ! -d ".venv" ]; then
  echo -e "${BLUE}Creating virtual environment...${NC}"
  python3 -m venv .venv
  echo -e "${GREEN}✓ Virtual environment created${NC}"
fi

# Activate venv
source .venv/bin/activate

# Install dependencies if needed
if [ ! -f ".venv/deps_installed" ] || [ "requirements.txt" -nt ".venv/deps_installed" ]; then
  echo -e "${BLUE}Installing dependencies...${NC}"
  pip install --upgrade pip > /dev/null 2>&1
  pip install -r requirements.txt
  touch .venv/deps_installed
  echo -e "${GREEN}✓ Dependencies installed${NC}"
fi

echo ""
echo -e "${GREEN}✓ Backend starting at http://localhost:8000${NC}"
echo -e "${BLUE}ℹ️  API docs: http://localhost:8000/docs${NC}"
echo ""

# Run FastAPI
uvicorn src.main:app --reload --host 0.0.0.0 --port 8000
