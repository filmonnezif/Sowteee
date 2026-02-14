# SOWTEE — Demo Runbook for Maximum Judge Confidence

This runbook is designed to reduce live-demo failure risk and increase score consistency.

---

## 1) Single-Path Demo Strategy (No branching)
Use one deterministic story:
1. Open `speaking` page
2. Capture scene
3. Show top suggestions
4. Select suggestion + send feedback
5. Repeat 2–3 rounds
6. Open learning dashboard and show metric movement

If any optional feature fails, skip it. Do not branch.

---

## 2) Pre-Demo Stabilization (T-30 min)
- Restart both services with fresh state
- Confirm backend health endpoint responds
- Confirm camera permission granted
- Confirm TTS path works once
- Confirm one user profile preloaded
- Confirm learning dashboard has baseline data

Command baseline:
- `./run.sh both`
- Health check: `http://localhost:8000/health`
- Frontend: `http://localhost:3001`

---

## 3) Reliability Hardening (Highest ROI)
- Keep one model/provider path active for demo
- Disable risky experimental toggles
- Pre-warm scene capture once before judges arrive
- Keep offline fallback screenshot/video ready

If network/API slows:
- Use cached or pre-captured scene
- Continue showing learning loop and metrics
- Say: "we designed graceful fallback to preserve communication continuity"

---

## 4) Stage Choreography (Second-by-second)
- 0:00 Hook sentence
- 0:20 Problem + claim
- 0:45 Live interactions start
- 1:40 Metrics proof screen
- 2:20 Impact + scale
- 2:45 Closing line

Assign roles:
- Speaker A: narrative
- Operator B: keyboard/mouse only
- Timekeeper C: hand signal at 2:20 and 2:45

---

## 5) Mandatory Screens to Prepare (Backups)
Keep these images in one folder and tab-opened:
1. Main speaking screen with suggestions
2. Feedback selection event visible
3. Learning dashboard with improvement timeline
4. Health page showing system up

If live fails, continue pitch with screenshots + recorded 20s clip.

---

## 6) What Judges Must Hear Exactly
- "Self-improvement is measured, not claimed."
- "We adapt strategy and memory after each user selection."
- "This reduces communication effort for ALS/MS users over time."

---

## 7) Red Flags to Avoid on Stage
- Explaining architecture too deeply before proof
- Showing logs/exceptions live
- Mentioning unresolved dependency/model issues
- Switching between too many features

---

## 8) 24-Hour Final Checklist
- [ ] Replace script metrics placeholders with real values
- [ ] Rehearse exactly 3:00 five times
- [ ] Rehearse failure-mode pivot once
- [ ] Export slides to PDF + keep local copy
- [ ] Freeze demo environment and avoid last-minute refactors
