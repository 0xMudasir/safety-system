# PINGO: AI-Enabled Intelligent Personal Safety & Threat Detection System

A mobile personal-safety app that alerts trusted contacts in an emergency, by push or by SMS when there is no internet, and watches journeys for route deviations and delays.

## Folders

| Folder | What it holds |
|---|---|
| `backend/` | Node.js 24 + Express 5 API in TypeScript, with Socket.IO signaling and PostgreSQL migrations |
| `mobile/` | Flutter app (Android; iOS later) |
| `infra/` | Docker Compose for development: PostgreSQL 18 and coturn |
| `admin/` | Admin dashboard (not built yet) |

## Setup

You need Git, Node.js 24, Docker Desktop, Flutter 3.50.2 and Android Studio (SDK and emulator).

The settings files are not in the repository. Copy each example file and fill it in:

```
cp infra/.env.example infra/.env
cp backend/.env.example backend/.env
cp mobile/env/dev.example.json mobile/env/dev.json
```

Also put the Firebase service account key (JSON) in `backend/` and set its file name in `backend/.env`, and put `google-services.json` in `mobile/android/app/`.

## Run

```
# 1. Database and TURN server
cd infra
docker compose up -d --wait

# 2. Backend (http://localhost:3000/api/v1/health)
cd backend
npm ci
npm run migrate
npm run dev

# 3. Mobile app on an emulator
cd mobile
flutter pub get
flutter run --dart-define-from-file=env/dev.json
```

## Tests

```
cd backend
npm run lint
npm test

cd mobile
flutter analyze
flutter test
```
