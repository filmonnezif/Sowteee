# Sowteee — Hackathon Submission

## Inspiration
Sowteee was inspired by people who can think clearly but cannot speak quickly due to ALS/MS and related motor conditions. Stephen Hawking’s story highlighted this exact gap: intelligence is intact, but expression speed is limited. We wanted to build AAC that adapts to the person, not force the person to adapt to static tools.

## What it does
Sowteee is a self-learning communication agent for the voiceless. It captures eye-gaze input, predicts likely phrases, lets the user accept/edit quickly, and speaks naturally. After each interaction, it learns from user feedback so the next suggestion is better.

## How we built it
- Frontend: Nuxt 3 + Vue + Tailwind
- Backend: FastAPI orchestration + strategy manager
- AI: AWS Bedrock for multimodal reasoning, memory, and translation
- Voice: ElevenLabs TTS for natural speech output
- Data: Profile memory + learning metrics + feedback logs

Core loop: **Eye-Gaze Input → Predict → Select/Edit → Speak → Learn**.

## Challenges we ran into
- Keeping latency low enough for real-time communication
- Balancing aggressive prediction with user trust and control
- Stabilizing feedback learning so it improves fast without noisy drift
- Keeping demo UX simple under strict hackathon time constraints

## Accomplishments that we're proud of
- End-to-end working adaptive AAC demo
- Real-time loop that improves suggestions from user actions
- Successful integration of AWS Bedrock + ElevenLabs in one communication workflow
- Clear, measurable improvement signals (accuracy, acceptance, vocabulary, latency)

## What we learned
Assistive AI is not only about better models. It is about dignity, speed, trust, and personalization. Small interaction signals (accept/reject/edit) are highly valuable and can drive meaningful improvement within a session.

## What's next for Sowteee
- Pilot with clinics, rehab centers, and caregivers
- Expand language and dialect support
- Improve long-term personalization models
- Add stronger outcome tracking (fatigue, communication speed, quality-of-life indicators)
- Package deployment for easier clinical/home onboarding

## Tech used
Python, TypeScript, JavaScript, FastAPI, Nuxt 3, Vue 3, Tailwind CSS, AWS Bedrock, ElevenLabs API, Chroma, SQLite, Docker, Docker Compose.

## Quick run
```bash
./run.sh
```
