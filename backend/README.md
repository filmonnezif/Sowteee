# SOWTEE Backend

The FastAPI backend for SOWTEE - providing the agentic orchestrator, vision analysis, and memory services.

## Quick Start

```bash
# Install dependencies
uv sync

# Configure environment
cp .env.example .env
# Edit .env and add your GEMINI_API_KEY

# Run the server
uv run uvicorn src.main:app --reload --port 8000
```

## API Documentation

Once running, visit:
- Swagger UI: http://localhost:8000/docs
- ReDoc: http://localhost:8000/redoc

## Architecture

### Agentic Orchestrator

The core `AgenticOrchestrator` class implements the **Perceive-Reason-Act-Learn** loop:

```python
# Simplified flow
async def process_frame(request):
    # PERCEIVE: Analyze visual scene
    visual_context = await vision_service.analyze_scene(image)
    
    # REASON: Retrieve memories and synthesize intent
    memories = await memory_service.retrieve_relevant_memories(user_id, visual_context)
    
    # ACT: Generate phrase predictions
    predictions = await intent_service.predict_intent(visual_context, memories)
    
    return predictions

# LEARN: Called when user selects a phrase
async def process_feedback(feedback):
    await memory_service.store_selection(user_id, phrase, visual_context)
```

### Services

- **VisionService**: Gemini 1.5 Flash integration for scene understanding
- **MemoryService**: ChromaDB vector store for personalized learning
- **IntentPredictionService**: Combines vision + memory for phrase generation

## Development

```bash
# Run with auto-reload
uv run uvicorn src.main:app --reload

# Type checking
uv run mypy src/

# Linting
uv run ruff check .

# Tests
uv run pytest
```
