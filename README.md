# AI-Enabled Intelligent Personal Safety & Threat Detection System

Final Year Project (FYP2 → FYP3), BS Software Engineering, Air University Islamabad.

A mobile personal safety system for **Android and iOS**. It helps a person (the *safety user*) get help from people they trust (*trusted contacts*) before, during and after an unsafe situation. Critical safety functions run **on the phone and keep working without internet**. A backend handles alerts, sync and voice setup, and a web **admin dashboard** lets administrators run the system without seeing anyone's personal safety data.

> **Status:** the backend is complete, and the mobile app has Emergency Activation, Emergency Communication and Journey Monitoring working; module tests for the 60 % checkpoint are next. Progress is tracked in [`CLAUDE.md`](CLAUDE.md) and the full plan in [`docs/DEVELOPMENT_PLAN.md`](docs/DEVELOPMENT_PLAN.md).

<!-- Screenshots: add phone screenshots of Home, the SOS screen and the active journey to docs/images/ and show them here. -->

## Features built so far

- **Three ways to call for help:** hold the SOS button for 2 seconds, press the power button 3 times (Android), or a discreet triple tap on the Home greeting.
- **Safety checks:** "Are you safe?" with a countdown; no answer, or "I need help", starts the emergency automatically.
- **Alerts that work offline:** push alerts through Firebase Cloud Messaging when online, SMS with a Google Maps link when not, retries with back-off and a delivery status for every contact.
- **Live location during an emergency:** shared every 15 seconds with the chosen contacts, kept running in the background by an Android foreground service.
- **Journey monitoring:** Mapbox destination search and driving route, on-device tracking, route-deviation and delay detection that keep working without internet, and sync when the connection returns.
- **Trusted contacts:** picked from the phone's contacts and invited by SMS with an invite code.
- **Privacy by default:** encrypted local database (SQLCipher), journey trails kept only on the phone, English and Urdu (right-to-left).
- **Backend:** Express 5 and TypeScript REST API (API-01 to API-36), Socket.IO voice signaling, admin API and OpenAPI documentation checked by the tests.

---

## The problem and the idea

Most safety apps depend on the user noticing the danger and pressing SOS, and many stop working without internet. This system:

- gives the user **several ways to call for help**: press-and-hold SOS, a hardware button pattern, and a discreet action;
- **notices problems itself** during a journey (route deviation, delay, unusual risk) and first asks *"Are you safe?"*. If the user can't answer, it escalates automatically;
- **reaches contacts even offline**: push alerts when the phone has internet, SMS with a map link when it doesn't;
- keeps the user's **location and routines on the phone** by default. Location is shared only during an emergency, and only with contacts the user chose.

---

## System at a glance

```
                 Firebase Authentication · Firebase Cloud Messaging · Mapbox
                          ▲                     ▲                 ▲
                          │                     │                 │
┌──────────────────────────────┐  HTTPS / WSS  ┌──────────────────────────────────┐   HTTPS   ┌────────────────────┐
│ Mobile app (Flutter)         │◄────────────► │ Linux VM (Docker)                │◄──────────│ Admin dashboard    │
│ Android + iOS                │               │  Nginx → Backend (Node.js 24,    │           │ React + Vite + TS  │
│ M1–M8 · encrypted local DB   │◄── WebRTC ───►│  Express 5, Socket.IO 4)         │           └────────────────────┘
│ offline queue · on-device    │   via TURN    │  PostgreSQL 18 · coturn (TURN)   │
│ risk detection               │               └──────────────────────────────────┘
└──────────────┬───────────────┘
               │ SMS when there is no internet
               ▼
        Trusted contacts' phones
```

| Subsystem | Technology | Role |
|---|---|---|
| Mobile application | Flutter (Dart); drift with SQLCipher | Every user-facing feature, risk detection on the phone, journey monitoring, SMS fallback, encrypted local storage, sync queue |
| Backend services | Node.js 24 LTS, Express 5, TypeScript, Socket.IO 4 | Verifies sign-in tokens, sync endpoints, push alerts through FCM, voice signaling, admin API, security logging |
| Server database | PostgreSQL 18 | Synced user, contact, journey, incident and alert data; reachable only by the backend |
| TURN server | coturn | Relays SOS voice when phones can't connect directly |
| Reverse proxy | Nginx | HTTPS, serves the admin dashboard, forwards API and Socket.IO traffic |
| Admin dashboard | React, Vite, TypeScript | Account management, system health, alert totals, security logs, default settings |

**Architecture style:** client-server, **offline-first**, modular, layered and event-driven (SRS Section 4.2, ADR-1 to ADR-15).

---

## The eight modules

| Module | What it does |
|---|---|
| **M1** Emergency Activation | Manual SOS (hold 2 s), hardware trigger, discreet activation, safety check, escalation, "I'm safe" |
| **M2** Context-Aware Risk Detection | Rule-based risk scoring plus on-device learning of the user's normal patterns, during journeys |
| **M3** Smart Journey Monitoring | Driving route at start, location tracking, route deviation, ETA, delay detection, offline monitoring |
| **M4** Emergency Communication | Push alerts, SMS fallback, location sharing, retry, per-contact alert status |
| **M5** Instant SOS Voice | In-app push-to-talk voice over WebRTC; authorized contacts join automatically |
| **M6** Evidence Capture and Security | Incident location and typed details, sync, per-incident sharing, restore on a new phone |
| **M7** System Reliability | Connectivity detection, offline queue, retry, low-battery handling, recovery, status |
| **M8** Privacy and Consent | Sign-in, mandatory onboarding permissions, trusted contacts, preferences, consent, profile backup |

---

## Technology stack

| # | Item | Choice |
|---|---|---|
| 1 | Mobile framework | Flutter (Dart), one codebase for Android and iOS |
| 2 | On-device database | drift with SQLCipher (via the `sqlite3` package's SQLCipher source) |
| 3 | Backend | Node.js 24 LTS + Express 5, TypeScript |
| 4 | Server database | PostgreSQL 18 |
| 5 | Authentication | Firebase Authentication (email + password; admin role via custom claims) |
| 6 | Real-time signaling | Socket.IO 4 |
| 7 | Voice | flutter_webrtc + coturn |
| 8 | Push notifications | Firebase Cloud Messaging (HTTP v1 via firebase-admin) |
| 9 | SMS fallback | On-device SMS (no SMS gateway) |
| 10 | Maps and routing | Mapbox (Maps SDK for Flutter, Directions API, driving profile only) |
| 11 | Hosting | Single Linux VM with Docker |
| 12 | Build environment | VS Code for coding; Android SDK and emulators from Android Studio; Codemagic for iOS builds |
| 13 | Admin dashboard | React + Vite + TypeScript |
| 14 | Reverse proxy | Nginx |

Platforms: Android 10 (API 29) to Android 16 (API 36) as primary, iOS 15 and later. Admin dashboard: current desktop Chrome, Edge, Firefox and Safari. Languages: the mobile app is in English and Urdu (right-to-left); the admin dashboard is English only.

---

## Repository structure

```
safety-system/
├── CLAUDE.md                 ← progress tracker and rules for Claude Code (read first)
├── README.md                 ← this file
├── docs/
│   ├── DEVELOPMENT_PLAN.md   ← every step, its acceptance criteria and the 60 % checkpoint
│   ├── DECISIONS.md          ← decisions made during development + SRS sections still to complete
│   ├── SESSION_LOG.md        ← older session notes moved out of CLAUDE.md
│   └── srs/SRS.md            ← searchable copy of the SRS & SDS (Word file is the master)
├── backend/                  ← Node.js 24 + Express 5 + TypeScript API, Socket.IO signaling
├── mobile/                   ← Flutter app (Android + iOS)
├── admin/                    ← React + Vite + TypeScript admin dashboard
├── infra/                    ← Docker Compose, Nginx and coturn configuration, deploy scripts
├── .github/workflows/ci.yml  ← GitHub Actions: lint and tests on every pull request
└── .githooks/commit-msg      ← commit message check (local hook and CI)
```

---

## How development is organized

1. **Backend first, completely**: all REST endpoints (API-01 to API-35, and API-36 added in F9), Socket.IO voice signaling, push alerts, admin API, scheduled jobs, tests and API documentation.
2. **Then the mobile app**: the foundation, then the major modules one by one, with the UI built from the finalized Figma design.
3. **60 % checkpoint**: the complete backend plus **three major frontend modules** working end to end, exactly as they will work in the finished app (see below).
4. **Then the rest**: remaining modules, the admin dashboard, deployment and final testing.

Every step has acceptance criteria and must pass lint and tests before it is marked done.

---

## Major modules chosen for the 60 % checkpoint

Sign-in is not a major module, so it doesn't count. The checkpoint shows these three, built completely:

| Module | Why it was chosen |
|---|---|
| **M1 Emergency Activation** | It is the purpose of the whole system: every other module exists to support an emergency. It covers SOS (press and hold for 2 s), the safety check with its countdown, automatic escalation when the user can't answer, and ending the emergency with "I'm safe". |
| **M4 Emergency Communication** | An SOS only helps if it reaches someone. This module shows the system's key differentiator: **push alerts with internet, SMS with a Google Maps link without it**, retries, and the delivery status of every alert. It also exercises most of the backend (alerts, FCM, incidents, the trusted contact's emergency screen). |
| **M3 Smart Journey Monitoring** | It shows the "smart", proactive side: the system notices a **route deviation or delay by itself** and starts a safety check. Monitoring keeps working **offline** once the route is stored. It also demonstrates Mapbox integration and journey sync. |

Together they form one complete story for the demo: *start a journey → go off route → no answer to the safety check → contacts get a push alert or SMS with your location → "I'm safe" tells them you're fine.*

**Supporting pieces built only as far as these three need them:** sign-in and onboarding permissions (M8), trusted contacts with invites (M8), the incident record created by an SOS (M6), and the offline queue and connectivity detection (M7).

**Why not the others yet:**
- **M2 Risk Detection** needs real journey data from M3 to learn from, so it comes right after the checkpoint.
- **M5 SOS Voice** depends on a deployed TURN server and two live apps, which adds infrastructure risk to a demo.
- **M6, M7 and M8** are only partly needed for the checkpoint, and their remaining screens are lower-risk.

---

## Getting started

Prerequisites: Git, Node.js 24 LTS, Docker Desktop, Flutter SDK 3.50.2, Android Studio (Android SDK and an emulator), and VS Code with the extensions it recommends from `.vscode/extensions.json`.

```bash
# clone
git clone https://github.com/0xMudasir/safety-system.git
cd safety-system
git config core.hooksPath .githooks       # once per clone: turn on the commit message check

# development services: PostgreSQL 18 + coturn (after step S2)
cd infra && cp .env.example .env          # replace every change-me value; never commit .env
docker compose up -d --wait               # PostgreSQL on 127.0.0.1:5433, TURN on port 3478
cd ..

# backend (after step B1)
cd backend && cp .env.example .env        # fill in local values, incl. the Firebase key path; never commit .env
npm install && npm run migrate && npm run dev   # http://localhost:3000/api/v1/health

# mobile (after step F1)
# first put the team's Firebase app files in place (never commit them):
#   mobile/android/app/google-services.json and mobile/ios/Runner/GoogleService-Info.plist
cd mobile && cp env/dev.example.json env/dev.json   # 10.0.2.2 is this computer, seen from the emulator
# then set MAPBOX_ACCESS_TOKEN in env/dev.json to the team's Mapbox public token (pk.)
flutter pub get
flutter run --dart-define-from-file=env/dev.json
```

Accounts the team needs (Firebase, Mapbox, Apple Developer, Codemagic, a cloud VM) are listed in `docs/DEVELOPMENT_PLAN.md`, with the step at which each one is needed.

---

## Backend

One Node.js 24 + Express 5 service in TypeScript (`backend/`): the REST API at `/api/v1` (API-01 to API-36), Socket.IO signaling for SOS voice at `/api/v1/socket.io`, the admin API under `/api/v1/admin`, and two scheduled jobs. PostgreSQL 18 holds the data; Firebase verifies sign-in tokens and sends push alerts; coturn relays voice.

### How the code is organized

- `src/modules/<name>/`: one folder per feature, each split into routes → controller → service → repository, with `schemas` (request validation with zod), `model` and `openapi` (the endpoint's documentation). Services hold the business rules; repositories hold the SQL, always parameterized.
- `src/integrations/`: Firebase, push, TURN, health probes, the scheduler and the clock, each behind an interface, so tests use fakes.
- `src/core/`: authentication, errors, logging, request validation, the OpenAPI builder and Socket.IO set-up.
- `src/jobs/`: the health check every 5 minutes (AVL-1) and the daily deletion of log entries older than 90 days.
- `src/container.ts` wires everything together; `migrations/` holds the database schema as plain SQL.

### Commands (in `backend/`)

| Command | What it does |
|---|---|
| `npm run dev` | Starts the server and its jobs, restarting on changes |
| `npm run migrate` / `npm run migrate:down` | Applies the migrations / reverts the latest one |
| `npm run lint` | Type-check, ESLint and Prettier; must be clean |
| `npm test` | Unit tests, and database tests against the infra PostgreSQL |
| `npm run test:coverage` | The same, failing below 70 % line coverage of the services (MNT-2); report in `coverage/` |
| `npm run admin:grant -- <email>` | Gives an existing Firebase account the admin role |

### API documentation

With `npm run dev`, the OpenAPI 3.1 document is at <http://localhost:3000/api/v1/docs> (development only). It is generated from the same zod schemas that validate the requests, and every API test checks each answer against it, so the documentation can't drift from the code.

### Tests

Every test name starts with the requirement it covers (for example `API-09 ...`), which gives the traceability matrix. External services are faked; the database tests run against a real PostgreSQL 18.

---

## Mobile app

One Flutter app for Android (API 29 to 36) and iOS 15+, shown on the phone as **PINGO** (`com.fyp.safetysystem`).

### How the code is organized

- `lib/main.dart` → `bootstrap.dart` (reads the build settings, starts Firebase from the team's app files, opens the local database and the offline queue, then starts the app) → `app.dart` (the app and its navigation).
- `lib/core/`: code shared by every feature: `config` (build settings, checked at start-up), `database` (the encrypted local database), `domain` (the shared enumerations), `network` (the backend API client), `platform` (phone services such as connectivity), `sync` (the offline queue), `di` (Riverpod providers), `routing` (go_router; every route is an `AppRoute`), and more as the steps add them.
- The local database is drift on SQLCipher: the file is encrypted with a random key made on the first run and kept in the Android Keystore or iOS Keychain. Its tables are in `lib/core/database/tables`; after changing one, run `dart run build_runner build` and commit the regenerated `app_database.g.dart` (CI checks it is up to date).
- `lib/features/<name>/`: one folder per feature, split into `data`, `domain` and `presentation`.
- Every change for the backend goes through the offline queue (`SyncQueue.enqueue`): it is saved in the local database, sent at once when the phone is online, and otherwise sent when the connection returns, emergency operations first. A failed send waits 5 s, then longer, up to 5 min.
- Build settings come from `env/<name>.json` through `--dart-define-from-file`; copy `env/dev.example.json` to start.
- Every text the user sees comes from `lib/core/l10n/arb` (`app_en.arb` and `app_ur.arb`, with the same messages); widget code holds no text of its own, and a test checks it. `flutter pub get` regenerates the Dart code from these files.
- The look comes from the team's Figma file: colours, text styles, spacing and sizes are tokens in `lib/core/theme`, and screens are built from the shared widgets in `lib/core/widgets` (buttons, text fields, status chips, header, navigation bar, cards and rows, switch, radio, banners, dialog). Widget code names no colour or font size of its own, and a test checks it. Icons are Tabler icons (`flutter_tabler_icons`); the font is the phone's own.
- In debug builds, a widget gallery at `/dev/widgets` shows every token and shared widget; it is not in release builds.
- Accounts (`lib/features/account`) use Firebase Authentication with email and password. The user is at one account stage: signed out, email not verified, profile missing or signed in. The router shows only that stage's screens. The stage is restored from the phone at start-up, so a signed-in user stays signed in without internet. Calls to the backend carry the user's Firebase ID token.
- After the first sign-in on a phone, "Before you start" (`lib/features/onboarding`) asks for every permission and setting the app needs: location all the time, contacts, SMS, notifications, microphone, and battery optimization and "Pause app activity if unused" off (only the items the phone has; an iPhone has four). Permissions go through `permission_handler`; the one Android setting it doesn't cover is read by Kotlin code in `MainActivity` (`UnusedAppSettingChannel.kt`), reached through `lib/core/platform`. The app checks again at every start and every return to it, and shows "App blocked" while an item is off, except during an emergency or a journey, which goes on until it ends.
- Pushes (`lib/features/push`) come through Firebase Cloud Messaging. While a user is signed in, the phone registers at every start and every sign-in, and sends its Firebase installation ID to the backend with the profile (`PUT /me`, through the offline queue); signing out unregisters it. The backend sends data messages only, so the app shows each notification itself, in the phone's language, whether it is on screen, in the background or closed (`showBackgroundPush`). Notifications go on one Android channel, "Emergency alerts", with one notification per emergency ("is safe" replaces "needs help"). Registration by installation ID must be turned on in `AndroidManifest.xml` and `Info.plist`, and a test checks both.
- Trusted contacts (`lib/features/contacts`): the user picks someone from the phone's contacts; the number is turned into international form with the country of the user's own number (`phone_numbers_parser`). The backend gives an invite code, and the phone sends it by SMS: Kotlin `SmsManager` on Android (`SmsChannel.kt`), the pre-filled message composer on iOS (`SmsChannel.swift`), both reached through `lib/core/platform/sms_sender.dart`. The contact stays Pending until they install the app, sign in, type the code under Invitations, see whose invite it is, and accept; the owner's list then shows them as Active. Switch changes and removals go through the offline queue. The screens open from the Contacts tab.
- Home (`lib/features/home`) is where a signed-in user lands. It greets the user, shows whether the phone is online, the SOS button and the journey card. The five main screens (Home, Journey, Contacts, Incidents, Settings) share the bottom navigation; the screens opened from them cover it and have a back arrow. Tabs whose part isn't built yet say "Coming soon". The phone's back button on another tab returns to Home.
- SOS (`lib/features/emergency`): pressing and holding the SOS button fills a red ring, and after 2 seconds the emergency starts (letting go early starts nothing; with a screen reader, the button's action starts it at once). The incident is saved on the phone and queued for the backend before anything else, so it works offline; the start location (up to 10 s) and the alerts follow without delaying it. While the emergency is going on, "Emergency active" is the only screen, also after a restart. The location comes from `geolocator`, reached through `lib/core/platform/location_source.dart`. The screen shows who sees the user's location, when it was last updated and where on a small map, and how each contact's alert is going, all read from the phone. "I'm safe" asks to confirm; confirming records the end once, queues it for the backend and returns to Home. The contacts selected for SOS sharing are then told: with internet the backend pushes "is safe" to them, and without it the phone sends each of them an SMS in the user's language.
- Safety checks (`lib/features/emergency`): journey monitoring and risk detection ask "Are you safe?" instead of starting an emergency. The check screen counts down the user's response time (60 s by default) and shows the reason, with "I'm safe" and "I need help"; a notification shows it while the app is not on screen. "I'm safe" records the answer; "I need help", or no answer in time, starts the emergency and the alerts. Each check and its outcome is kept on the phone and synced to the backend, and a check survives a restart. In debug builds, `flutter run --dart-define-from-file=env/dev.json --route /dev/safety-check` opens a button that starts a check 10 seconds later; journey monitoring starts real ones (see below), and risk detection will (R1).
- Power-button SOS (`lib/features/emergency`, Android only): with "Power-button SOS" turned on in Settings → Safety settings (it is off until the user turns it on), pressing the power button 3 times within 3 seconds starts the emergency the same way as the SOS button, also with the app closed and the phone locked. While it is on, a small Android foreground service keeps the app running and shows a "Power-button SOS is on" notification; it starts again after the phone restarts. The switch is kept on the phone only, and signing out turns it off. On iOS the switch is hidden.
- Discreet SOS (`lib/features/emergency`, Android and iOS): a quick triple tap (3 taps within 1.5 seconds) on the greeting at the top of Home starts the emergency the same way as the SOS button, but quietly: the screen doesn't change, and nothing marks the greeting as a control. The emergency screen shows when the user next comes back to the app (from another app, the home screen or the lock screen), restarts it, or holds SOS; then "I'm safe" ends it as usual.
- Alerts (`lib/features/alerts`): when an emergency starts, the phone alerts each active contact selected for SOS sharing, and no one else. With internet, one request asks the backend to push the alert to all of them, with the latest location the phone has (the phone first makes sure the backend has the emergency). The contacts it doesn't reach, or all of them when the backend can't be reached or there is no internet, get an SMS from the phone, one after another. When neither can go, the alerts wait as pending for a retry. Each contact's alert (push or SMS, and how it went) is kept on the phone and shown on the emergency screen, and one contact's failure doesn't stop the others.
- The alert SMS (`AlertSms`) goes automatically on Android through `SmsChannel.kt`, in the user's language: "<name> needs help…", the time and coordinates of the location, and a Google Maps link to it. It never waits for a new location: it uses the newest one the phone kept for the emergency, or else the last one the phone found. It goes only when the phone can send SMS (permission, SIM ready, mobile network); otherwise the alerts wait as pending. Each SMS result is queued for the backend (API-19) and sent once the phone is online.
- Alerts that haven't reached a contact are tried again while the emergency goes on: 5 seconds after it starts (or after the app restarts with it), then twice as long after each round that leaves someone waiting, up to 5 minutes, with no limit, and at once when the internet comes back. Each retry uses push when online, otherwise SMS when the phone can send, and goes only to the contacts not reached yet; the backend never pushes to a contact an SMS from the phone has already reached. A failed attempt shows "Retrying", and while anyone waits, the emergency screen says that PINGO keeps trying and suggests calling them or emergency services. "I'm safe" stops the retries before the contacts are told the user is safe, and alerts that never got through are recorded as failed.
- While the emergency goes on, the phone records the user's location every 15 seconds (one reading at a time, 10 seconds to find it) and queues each one for the backend, so the contact's screen shows the newest. When the phone can't find a location in time, it shares the last location it found, with the time it was taken, if that is newer than what was already shared, and records once that the location is unavailable. Readings stop the moment the emergency ends; one still under way is dropped, and nothing is recorded or sent after the end. On Android, a small foreground service of type `location` (`LocationService.kt`) keeps the app running while the emergency goes on, also with the app closed, the phone locked, or after a restart. Its silent notification says only "PINGO is running", so a discreet SOS stays discreet.
- On a trusted contact's phone, tapping the "needs help" notification, or an alert arriving while the app is open, opens "Emergency alert received": whose emergency it is, their latest location and when it was taken. The screen asks the backend again every 15 seconds while it is open, and at once when a push about the emergency arrives. When the emergency ends, the screen says so; without internet, it keeps the last location under an offline strip. During the user's own emergency or safety check, the notification waits. A map above the location shows where it is, and follows each new one.
- Start journey (`lib/features/journey`), on the Journey tab: the user searches for a destination by name or address. The search goes to Mapbox's Search Box API once the user stops typing (at least 3 letters), returns up to 5 places near the phone's last known location in the app's language, and says what to do when nothing is found, there is no internet, or the service fails. The search sends only the app's public Mapbox token, never the user's sign-in token. Choosing a place shows it on the map with the user's own location, both framed together. The map (`AppMap`, Mapbox's light style through `lib/core/platform/mapbox_map_view.dart`) can't be moved by hand, so the screen scrolls; it keeps Mapbox's logo and attribution.
- Once a destination is chosen, the app asks Mapbox's Directions API (driving only, the same public token) for the route from the user's location, draws it on the map as a black line, and shows its distance and how long the drive takes. Start monitoring asks for the route again and starts the journey with it: the route (as Mapbox's `polyline6` text) and the expected arrival time (the start plus the drive's time) are kept in the phone's encrypted database, so monitoring needs no internet from then on. Without internet, the journey doesn't start and the user is told to connect and try again; the screen also says when the location isn't known, no road leads to the place, or the service fails, and Start monitoring tries again. Only one journey goes on at a time. Once it starts, the Journey tab shows Active journey.
- While a journey goes on, the app reads the location at its start and then every 15 seconds, and keeps each point in the phone's encrypted database only: the trail is never sent to the backend, and it is deleted 30 days after the journey ends. A reading the phone can't give within 10 seconds, or doesn't report as valid, is skipped, and the next one tries again. The same small Kotlin foreground service as an emergency's location sharing (`LocationService`) keeps the tracking going with the app in the background or closed and the screen off, with the same neutral notification ("PINGO is running"); it stays on while a journey or an emergency needs it, so ending one never stops the other. A journey going on when the app or the phone restarts is tracked again. In debug builds, `--route /dev/journey` shows the points kept for the journey going on and their largest gap (PER-2: at most 30 seconds).
- Each point is checked against the route at once, on the phone, without internet. When the user is farther from the route than their deviation threshold (100 m by default) for 3 readings in a row, the app asks "Are you safe?" with the reason "You've left your planned route"; a single reading off the route, as when GPS jumps, never counts, and staying off the route asks only once. After each reading the app also works out when the user will arrive: the rest of the route at the pace planned at the start. When that is later than the arrival planned at the start by more than the delay threshold (10 minutes by default), it asks once per journey, also without a location, but not at the destination. These checks never start an emergency themselves: only "I need help", or no answer in time, does. The journey's summary (destination, start time, status; never the route or the trail) is queued for the backend when the journey starts, so its safety checks can sync during the journey. `/dev/journey` also shows whether the user is on the route, the distance left and the expected arrival.
- Active journey, on the Journey tab while a journey goes on (Home's journey card opens it with "View journey"): the map shows the route, the user's last known place and the destination; under it, where to, "On route" or "Off route", the arrival time and the distance left along the route, updated after each reading. A dark strip says when the phone is offline, as monitoring goes on without internet. If the location permission is turned off during the journey, a note says so with "Open phone settings", and the journey goes on; the app is blocked only once it ends. The small SOS button works as on Home (hold for 2 seconds). After "I'm safe" on a journey's safety check, the app returns here.
- End journey asks to confirm, then records the end once on the phone, stops the tracking and its notification, and goes Home. The journey's summary is queued again with its end time and status `ended`, so a journey started and ended offline, with its safety checks, reaches the backend by itself when internet comes back: the summary first, then its checks, each sent once. An end that can't be saved on the phone is reported on the screen, and the journey goes on so the user can try again.

### Commands (in `mobile/`)

| Command | What it does |
|---|---|
| `flutter run --dart-define-from-file=env/dev.json` | Runs the app on the emulator or a connected phone |
| `flutter run --dart-define-from-file=env/dev.json --route /dev/widgets` | Opens the widget gallery (debug builds only) |
| `flutter test` | Unit and widget tests |
| `flutter drive --driver=test_driver/integration_test.dart --target=integration_test/journey_flow_test.dart -d <device>` | The on-device test of a journey that leaves its route, through the safety check to the emergency, with the SOS and journey timings (PER-1 to PER-3) written to `build/integration_response_data.json`; about 5 minutes on an Android phone or emulator. Results are kept in [`docs/test-results/`](docs/test-results/) |
| `flutter analyze` | Static analysis; must report no issues |
| `dart format lib test integration_test test_driver` | Formats the code (CI fails on unformatted code) |
| `dart run build_runner build` | Regenerates the database code after a table changes |

---

## Security

- No secret, key or password is ever committed. Each app has an `.env.example` (or `env/*.example.json`) with placeholder values only.
- The phone's database is encrypted (SQLCipher) and its key is kept in secure storage (Android Keystore / iOS Keychain).
- The backend verifies a Firebase ID token on every protected request and checks the admin claim on admin routes.
- Logs never contain locations, incident text, passwords, tokens or passphrases (SEC-8).

---

## Documentation

| File | Purpose |
|---|---|
| [`CLAUDE.md`](CLAUDE.md) | Rules, current progress and the next step, for each Claude Code session |
| [`docs/DEVELOPMENT_PLAN.md`](docs/DEVELOPMENT_PLAN.md) | Full step-by-step plan, accounts needed, checkpoint definition |
| [`docs/DECISIONS.md`](docs/DECISIONS.md) | Every decision taken during development, and the SRS sections to complete afterwards |
| [`docs/srs/SRS.md`](docs/srs/SRS.md) | Searchable copy of the SRS & SDS |

---

## Roadmap

- [x] Complete backend (API-01 to API-36, signaling, admin API, scheduled jobs)
- [x] Mobile foundation: accounts, onboarding, encrypted storage, sync queue, push, trusted contacts
- [x] M1 Emergency Activation, M4 Emergency Communication, M3 Smart Journey Monitoring
- [ ] Module tests and the 60 % checkpoint demo on real phones
- [ ] M6 Evidence and incidents
- [ ] M2 Risk detection and profile backup
- [ ] M5 Instant SOS voice
- [ ] M7 reliability, settings and language
- [ ] Admin dashboard
- [ ] Deployment and final testing

## License

Released under the [MIT License](LICENSE).

## Contact

Mudasir Ali, Air University, Islamabad · GitHub [@0xMudasir](https://github.com/0xMudasir)
