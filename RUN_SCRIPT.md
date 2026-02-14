# Running Sowtee without Docker

The `run.sh` script allows you to run the Sowtee application without needing a dev container by using Python virtual environments.

## Prerequisites

- **Node.js** (v18+)
- **Python 3** (v3.8+)
- **npm** (comes with Node.js)

## Quick Start

```bash
./run.sh
```

This will:
1. Create a Python virtual environment for the backend
2. Install all backend dependencies
3. Install all frontend dependencies
4. Start both the backend (port 8000) and frontend (port 3001) servers

## Available Commands

### Setup Only
```bash
./run.sh setup
```
Installs dependencies without starting the servers.

### Backend Only
```bash
./run.sh backend
```
Sets up and runs only the backend FastAPI server (port 8000).

### Frontend Only
```bash
./run.sh frontend
```
Sets up and runs only the frontend Nuxt server (port 3001).

### Both (Default)
```bash
./run.sh both
# or simply:
./run.sh
```
Sets up and runs both servers. The backend runs in the background, frontend runs in the foreground.

## Accessing the Application

- **Frontend**: http://localhost:3001
- **Backend**: http://localhost:8000
- **API Docs**: http://localhost:8000/docs

## Stopping the Application

Press `Ctrl+C` to stop the frontend server. The backend will automatically stop as well.

## Logs

- Backend logs: `/tmp/sowtee-backend.log` (when running in both mode)

You can view live logs with:
```bash
tail -f /tmp/sowtee-backend.log
```

## Virtual Environment

The Python virtual environment is stored in `backend/.venv/`. If you need to manually activate it:

```bash
source backend/.venv/bin/activate
```

To deactivate:
```bash
deactivate
```

## Troubleshooting

### Port Already in Use
If port 3000 or 8000 is already in use, the frontend will automatically use port 3001 instead.

### Fresh Dependencies Install
If you encounter dependency issues, clean and reinstall:

```bash
# Backend
cd backend && rm -rf .venv && python3 -m venv .venv && source .venv/bin/activate && pip install -r requirements.txt && cd ..

# Frontend
cd frontend && rm -rf node_modules package-lock.json && npm install && cd ..
```

### Python Virtual Environment Issues
If you encounter issues with the virtual environment, delete and recreate it:

```bash
rm -rf backend/.venv
./run.sh setup
```
