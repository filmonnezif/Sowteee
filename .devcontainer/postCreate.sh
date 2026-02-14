#!/usr/bin/env bash
set -euo pipefail

echo "???? Sowtee devcontainer: Quick setup..."

# Ensure PATH includes uv
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

# Install frontend dependencies with pnpm (fast, uses cache volume)
if [ -f "frontend/package.json" ]; then
  echo "???? Installing frontend dependencies..."
  cd frontend && pnpm install --frozen-lockfile 2>/dev/null || pnpm install && cd ..
fi

# Install backend dependencies with uv (10-100x faster than pip)
if [ -f "backend/pyproject.toml" ] || [ -f "backend/requirements.txt" ]; then
  echo "???? Installing backend dependencies..."
  cd backend
  if [ -f "pyproject.toml" ]; then
    uv sync 2>/dev/null || uv pip install -e . || true
  elif [ -f "requirements.txt" ]; then
    uv venv .venv 2>/dev/null || true
    uv pip install -r requirements.txt || true
  fi
  cd ..
fi

# Version info
echo ""
echo "??? Setup complete!"
echo "   Node: $(node -v)"
echo "   pnpm: $(pnpm -v)"
echo "   Python: $(python3 --version)"
echo "   uv: $(uv --version 2>/dev/null || echo 'not found')"
echo ""
echo "???? Quick commands:"
echo "   Frontend: cd frontend && pnpm dev"
echo "   Backend:  cd backend && uv run uvicorn src.main:app --reload"
