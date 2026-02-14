#!/usr/bin/env bash
set -euo pipefail

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Function to print colored output
print_info() {
  echo -e "${BLUE}ℹ️  $1${NC}"
}

print_success() {
  echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
  echo -e "${RED}✗ $1${NC}"
}

print_warning() {
  echo -e "${YELLOW}⚠️  $1${NC}"
}

# Check if Node.js is installed
check_nodejs() {
  if ! command -v node &> /dev/null; then
    print_error "Node.js is not installed. Please install Node.js first."
    exit 1
  fi
  print_success "Node.js $(node -v) found"
}

# Check if Python is installed
check_python() {
  if ! command -v python3 &> /dev/null; then
    print_error "Python3 is not installed. Please install Python3 first."
    exit 1
  fi
  print_success "Python $(python3 --version) found"
}

# Setup backend
setup_backend() {
  print_info "Setting up backend..."
  cd "$SCRIPT_DIR/backend"

  # Create virtual environment if it doesn't exist
  if [ ! -d ".venv" ]; then
    print_info "Creating Python virtual environment..."
    python3 -m venv .venv
    print_success "Virtual environment created"
  fi

  # Activate virtual environment
  source .venv/bin/activate

  # Upgrade pip
  print_info "Upgrading pip..."
  pip install --upgrade pip > /dev/null 2>&1

  # Install backend dependencies
  if [ -f "requirements.txt" ]; then
    print_info "Installing backend dependencies..."
    pip install -r requirements.txt
    print_success "Backend dependencies installed"
  fi

  cd "$SCRIPT_DIR"
}

# Setup frontend
setup_frontend() {
  print_info "Setting up frontend..."
  cd "$SCRIPT_DIR/frontend"

  # Check if pnpm is installed, otherwise use npm
  if command -v pnpm &> /dev/null; then
    print_info "Installing frontend dependencies with pnpm..."
    pnpm install
  else
    print_warning "pnpm not found, using npm instead"
    print_info "Installing frontend dependencies with npm..."
    npm install
  fi

  print_success "Frontend dependencies installed"
  cd "$SCRIPT_DIR"
}

# Run backend
run_backend() {
  print_info "Starting backend server..."
  cd "$SCRIPT_DIR/backend"

  # Activate virtual environment
  source .venv/bin/activate

  # Run FastAPI with uvicorn
  print_success "Backend running at http://localhost:8000"
  print_info "API docs available at http://localhost:8000/docs"
  
  uvicorn src.main:app --reload --host 0.0.0.0 --port 8000
}

# Run frontend
run_frontend() {
  print_info "Starting frontend development server..."
  cd "$SCRIPT_DIR/frontend"

  # Use pnpm if available, otherwise npm
  if command -v pnpm &> /dev/null; then
    print_success "Frontend running at http://localhost:3000"
    pnpm dev
  else
    print_success "Frontend running at http://localhost:3000"
    npm run dev
  fi
}

# Main script
main() {
  echo ""
  echo -e "${BLUE}🚀 Sowtee - Virtual Environment Setup${NC}"
  echo ""

  # Check prerequisites
  check_nodejs
  check_python

  # Parse command line arguments
  MODE="${1:-both}"

  case "$MODE" in
    backend)
      setup_backend
      run_backend
      ;;
    frontend)
      setup_frontend
      run_frontend
      ;;
    both)
      setup_backend
      setup_frontend
      echo ""
      print_info "All setup complete! Starting both servers..."
      echo ""
      print_warning "Starting backend in the background and frontend in foreground"
      print_info "To stop the app: Press Ctrl+C"
      echo ""

      # Start backend in background
      cd "$SCRIPT_DIR/backend"
      source .venv/bin/activate
      uvicorn src.main:app --reload --host 0.0.0.0 --port 8000 > /tmp/sowtee-backend.log 2>&1 &
      BACKEND_PID=$!
      print_success "Backend started (PID: $BACKEND_PID)"
      print_info "Backend logs: tail -f /tmp/sowtee-backend.log"
      echo ""

      # Wait a moment for backend to start
      sleep 2

      # Start frontend in foreground
      cd "$SCRIPT_DIR/frontend"
      if command -v pnpm &> /dev/null; then
        pnpm dev
      else
        npm run dev
      fi

      # Cleanup on exit
      trap "kill $BACKEND_PID 2>/dev/null || true" EXIT
      ;;
    setup)
      setup_backend
      setup_frontend
      print_success "Setup complete!"
      echo ""
      echo -e "${BLUE}To start the app, run:${NC}"
      echo "  $0 both        # Run both backend and frontend"
      echo "  $0 backend     # Run only backend"
      echo "  $0 frontend    # Run only frontend"
      ;;
    *)
      print_error "Unknown mode: $MODE"
      echo ""
      echo "Usage: $0 [mode]"
      echo ""
      echo "Modes:"
      echo "  setup       - Install dependencies only"
      echo "  backend     - Setup and run backend only"
      echo "  frontend    - Setup and run frontend only"
      echo "  both        - Setup and run both (default)"
      exit 1
      ;;
  esac
}

main "$@"
