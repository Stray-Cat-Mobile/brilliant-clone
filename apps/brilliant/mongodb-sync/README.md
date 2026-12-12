# Sakura Neko Brain — MongoDB Sync API

Backend service (Node.js 22 + official `mongodb` driver) to synchronize **lessons/courses** and **user learning data** (XP, streaks, combo, subject accuracy, completed nodes, profile & settings) for the iOS app.

## MongoDB Collections
1. `courses`: Stores full STEM courses (`slug`, `title`, `chapters`, `nodes`, `interactiveSteps`, `updatedAt`).
2. `users`: Stores per-user sync state keyed by `syncUserId` with conflict-safe monotonic merge (`totalXP`, `bestCombo`, `completedNodeKeys`, `courseProgress`, `streakStats`, `subjectStats`, `user`, `notificationPreferences`, `revision`).
3. `sync_logs`: 30-day TTL audit trail of sync operations.

## Quick Start
```bash
cd apps/brilliant/mongodb-sync
npm install
cp .env.example .env
# Edit .env with your MongoDB Atlas or local MONGODB_URI
npm start
```

## Endpoints
- `GET /health` — MongoDB connection & document count check
- `GET /api/v1/lessons/sync` — Pull all courses & lessons from MongoDB
- `POST /api/v1/lessons/sync` — Upsert courses/lessons catalog (`{ "courses": [...] }`)
- `GET /api/v1/lessons/courses/:slug` — Fetch a single course by slug
- `GET /api/v1/users/:syncUserId/sync` — Pull user progress & profile from MongoDB
- `PUT /api/v1/users/:syncUserId/sync` — Merge & persist user progress & profile to MongoDB
- `DELETE /api/v1/users/:syncUserId/sync` — Reset user progress in MongoDB
- `POST /api/v1/ai/explain` — Step-by-step Vietnamese explanation via Gemini (`GEMINI_API_KEY`)
- `POST /api/v1/ai/generate-quiz` — Generate fresh STEM quiz steps via Gemini (`GEMINI_API_KEY`)

## Tests
```bash
npm test
```
