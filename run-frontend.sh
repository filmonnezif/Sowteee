#!/usr/bin/env bash
set -euo pipefail

# Color codes
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo -e "${BLUE}🚀 Starting Sowtee Frontend${NC}"
echo ""

# Check Node.js
if ! command -v node &> /dev/null; then
  echo -e "${RED}✗ Node.js is not installed${NC}"
  exit 1
fi

cd "$SCRIPT_DIR/frontend"

# Install dependencies if needed
if [ ! -d "node_modules" ]; then
  echo -e "${BLUE}Installing dependencies...${NC}"
  if command -v pnpm &> /dev/null; then
    pnpm install
  else
    npm install
  fi
  echo -e "${GREEN}✓ Dependencies installed${NC}"
  echo ""
fi

echo -e "${GREEN}✓ Frontend starting...${NC}"
echo ""

# Run dev server
if command -v pnpm &> /dev/null; then
  pnpm dev
else
  npm run dev
fi
