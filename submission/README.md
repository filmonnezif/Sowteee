# SOWTEE - Submission Pack

## Ruya Hackathon 2026 Pitch Assets

- Deck (max 2 slides): `RUYA_WINNING_DECK.md`
- 3-minute script: `RUYA_3MIN_SCRIPT.md`
- Demo choreography & reliability runbook: `RUYA_DEMO_RUNBOOK.md`
- Judge Q&A bank: `RUYA_JUDGE_QA_BANK.md`

Use these four files as the canonical source for your live pitch and rehearsal.

---

# SOWTEE - Barebone Structure

This is a minimal, barebone structure of the SOWTEE (صوتي) project - The Self-Learning, Context-Aware Agentic Communication Bridge for patients with MS and ALS.

## Project Overview

SOWTEE is an AI-powered Augmentative and Alternative Communication (AAC) platform that uses multimodal AI to:
- Perceive the user's physical environment through computer vision
- Predict communicative intent based on visual context
- Learn from user selections to personalize predictions over time
- Support hybrid input methods (touch and eye-gaze tracking)

## Architecture

```
├── backend/                 # FastAPI Python backend
│   ├── src/
│   │   ├── main.py         # Main FastAPI application
│   │   ├── config.py       # Configuration management
│   │   ├── models/         # Pydantic data models
│   │   └── services/       # Core business logic
│   └── pyproject.toml      # Python dependencies
└── frontend/               # Nuxt 3 Vue frontend
    ├── components/         # Vue components
    ├── pages/             # Vue pages
    └── package.json       # Node.js dependencies
```

## Key Components

### Backend Services

1. **Agentic Orchestrator** (`services/orchestrator.py`)
   - Core reasoning engine implementing Perceive-Reason-Act-Learn loop
   - Manages session state and coordinates all services

2. **Vision Service** (`services/vision.py`)
   - Handles visual scene analysis using Gemini Vision API
   - Extracts objects and context from camera frames

3. **Memory Service** (`services/memory.py`)
   - Manages user memories using ChromaDB vector database
   - Stores and retrieves phrase selections with visual context

4. **Intent Service** (`services/intent.py`)
   - Predicts user intent based on visual context and memories
   - Generates phrase suggestions with confidence scores

### Frontend Components

1. **Main Page** (`pages/index.vue`)
   - Landing page with skill cards and navigation
   - Supports both touch and eye-gaze interaction modes

2. **Phrase Card** (`components/PhraseCard.vue`)
   - Displays predicted phrases with confidence and metadata
   - Supports selection via touch or eye-gaze dwell

3. **Camera Preview** (`components/CameraPreview.vue`)
   - Manages camera access and frame capture
   - Provides visual feedback for camera status

## Getting Started

### Prerequisites

- Python 3.11+ and uv (for backend)
- Node.js 18+ and pnpm (for frontend)
- Google Gemini API key

### Backend Setup

```bash
cd backend
uv sync
cp .env.example .env  # Add your GEMINI_API_KEY
uv run uvicorn src.main:app --reload --port 8000
```

### Frontend Setup

```bash
cd frontend
pnpm install
cp .env.example .env
pnpm dev
```

## API Endpoints

- `POST /api/v1/predict` - Get phrase predictions from camera frame
- `POST /api/v1/feedback` - Submit user selection feedback
- `GET /health` - Check system health

## Features Implemented (Barebone)

- ✅ Basic FastAPI backend structure
- ✅ Core service architecture (orchestrator, vision, memory, intent)
- ✅ Nuxt 3 frontend with main components
- ✅ Configuration management
- ✅ Basic API endpoints
- ✅ Responsive UI with Tailwind CSS

## Next Steps for Development

1. **Complete API Integration**
   - Implement actual Gemini Vision API calls
   - Set up ChromaDB for memory storage
   - Add real AI model integrations

2. **Enhance Frontend**
   - Add eye-gaze tracking with WebGazer.js
   - Implement text-to-speech functionality
   - Add more sophisticated UI components

3. **Add Skills System**
   - Implement speaking skill with letter cards
   - Add email and social media skills
   - Create skill management system

4. **Testing & Quality**
   - Add unit tests for services
   - Implement integration tests
   - Add error handling and logging

## Configuration

### Backend Environment Variables

```env
GEMINI_API_KEY=your_gemini_api_key
GEMINI_MODEL=gemini-1.5-flash
CHROMA_PERSIST_DIRECTORY=./data/chroma
TOP_K_PHRASES=3
```

### Frontend Environment Variables

```env
NUXT_PUBLIC_API_BASE_URL=http://localhost:8000
```

## License

This project is licensed under the MIT License - see the main project repository for details.

## Contributing

This barebone structure serves as a starting point. Feel free to extend and modify it according to your needs.

---

**Note**: This is a simplified version of the full SOWTEE project, containing the essential structure and core components to get started with development.
