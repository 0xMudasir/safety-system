# Development Plan

The complete build plan for the AI-Enabled Intelligent Personal Safety & Threat Detection System. Claude Code reads **only the step it is working on** (search for its ID, for example `### B4`). Progress is ticked off in `CLAUDE.md`, not here.

**Order:** setup → **complete backend** → mobile foundation → three major modules → **60 % checkpoint** → remaining modules → admin dashboard → deployment → final testing and SRS handoff.

**Requirement IDs** (FR, BR, UC, API, SED, PER, SEC, ...) refer to `docs/srs/SRS.md`. Where the SRS and `CLAUDE.md` / `docs/DECISIONS.md` differ, the latter win.

---

## Progress weights

| Phase | Steps | Weight | Running total |
|---|---|---|---|
| 0 · Setup | S1–S3 | 2 % | 2 % |
| 1 · Backend (complete) | B1–B12 | 30 % | 32 % |
| 2 · Mobile foundation and enablers | F1–F10 | 10 % | 42 % |
| 3 · M1 Emergency Activation | E1–E5 | 6 % | 48 % |
| 4 · M4 Emergency Communication | C1–C5 | 6 % | 54 % |
| 5 · M3 Smart Journey Monitoring | J1–J6 | 6 % | **60 % → CHECKPOINT** |
| 6 · M6 Evidence and Incidents | I1–I4 | 6 % | 66 % |
| 7 · M2 Risk Detection + profile backup | R1–R5 | 8 % | 74 % |
| 8 · M5 SOS Voice | V1–V4 | 7 % | 81 % |
| 9 · M7 completion, Settings, Language | P1–P4 | 5 % | 86 % |
| 10 · Admin dashboard | A1–A5 | 7 % | 93 % |
| 11 · Deployment and iOS release | D1–D5 | 4 % | 97 % |
| 12 · Final testing and SRS handoff | Q1–Q3 | 3 % | 100 % |

---

## Definition of Done (every step)

A step is done only when all of these are true:

1. The step's **"Done when"** list is met.
2. Lint and format pass with **zero warnings** (`npm run lint` / `flutter analyze`).
3. All tests pass, and new logic has tests. Test names include the requirement ID they prove, for example `it('API-09 rejects an invite already used (409)')`. This later builds the traceability matrix.
4. No hardcoded secrets, URLs, thresholds or user-facing strings (see the rules in `CLAUDE.md`).
5. Any decision taken is recorded in `docs/DECISIONS.md`.
6. `CLAUDE.md` is updated: the step ticked, **Next step** moved on, and a 2–3 line session log entry added.
7. Committed with a Conventional Commit message that ends with the step ID, for example `feat(backend): accept trusted contact invite [B5]`.

---

## Accounts, tools and hardware: when each is needed

Claude Code **stops and asks** the team before the step that needs an item it doesn't have.

| Needed at | Item | What for | Cost |
|---|---|---|---|
| S1 | Git repository host (team to choose, e.g. GitHub) | Version control, backup, collaboration | Free |
| S1 | Docker Desktop, Node.js 24 LTS, VS Code | Local backend, PostgreSQL 18 and coturn | Free for personal and education use |
| B3 | **Firebase project** with Email/Password sign-in enabled, plus a **service account key** (JSON) for the backend | Token verification, admin claims, FCM push | Free (Spark plan) |
| F1 | Flutter SDK (stable), Android Studio (Android SDK + emulator) | Mobile development and Android builds | Free |
| F1 | Firebase **Android and iOS app registrations** (`google-services.json`, `GoogleService-Info.plist`) | Firebase in the mobile app | Free |
| F2 | **Final Figma file link** | Building the UI exactly as designed | — |
| F8 | Two **Android phones with SIM cards** | Push and SMS testing between a safety user and a contact | — |
| J1 | **Mapbox account** and its public access token (`pk.`); no secret token, as the Android build downloads the SDK without credentials | Maps, routes and destination search | Free tier; check current limits |
| E/C/J iOS checks, D4 | **Apple Developer Program** membership, an **APNs key** uploaded to Firebase, an **iPhone** | Running on iPhones, iOS push notifications, TestFlight | USD 99 per year |
| E/C/J iOS checks, D4 | **Codemagic account** | Building the iOS app without a Mac | Free tier minutes |
| D1 | **Cloud VM provider** (still to be chosen), a **domain name**, HTTPS certificate source | Production deployment | Paid |

---

# Phase 0 · Setup (2 %)

### S1 · Repository and tooling
- **Build:**
  - the monorepo layout in `README.md`;
  - root `.gitignore` (covers `.env`, `env/*.json` except examples, `google-services.json`, `GoogleService-Info.plist`, service account keys, build output);
  - `.editorconfig`;
  - `.vscode/extensions.json` (Dart, Flutter, ESLint, Prettier, Docker);
  - Conventional Commits;
  - a CI workflow that runs lint and tests on every pull request (SRS 5.5 CI/CD step 2), using the tool from DECISIONS B-7.
- **Done when:** repository pushed to the team's host; `README.md`, `CLAUDE.md` and `docs/` committed; CI runs on a test pull request.
- **Needs:** Git host and CI tool from the team (DECISIONS B-7).

### S2 · Development infrastructure
- **Build:** `infra/docker-compose.yml` for development, with PostgreSQL 18 (named volume, health check) and coturn (development config using a shared secret from env). `infra/.env.example`.
- **Done when:** `docker compose up -d` starts both and PostgreSQL accepts connections.

### S3 · Confirm proposed decisions
- **Build:** nothing. Ask the team to confirm or change every item in `docs/DECISIONS.md` → **Section A** (library choices, default values).
- **Done when:** Section A items are marked Confirmed or replaced.

---

# Phase 1 · Backend (30 %)

**Architecture:** a modular monolith in TypeScript (strict). Each feature module has `routes → controller → service → repository`, with `schemas` for validation. External services (Firebase token checks, FCM, TURN credentials, clock, ID generator) sit behind interfaces in `src/integrations/` and are injected, so tests replace them with fakes. One composition root (`src/container.ts`) wires everything; no module imports another module's repository.

```
backend/src/
  app.ts  server.ts  container.ts
  config/        env schema (validated at start-up; the app refuses to start on a missing value)
  core/          errors (AppError + 5.3 error codes), logger, validation middleware, auth middleware, async handler
  db/            pool, transaction helper, migrations/
  integrations/  firebase (TokenVerifier, AdminClaims, PushSender), turn (TurnCredentialIssuer)
  modules/       health · users · contacts · journeys · risk-events · incidents · alerts · voice · profile-backup · admin
  realtime/      Socket.IO signaling
  jobs/          scheduler, log-retention, health-check
```

### B1 · Backend scaffold
- **SRS:** 5.3 conventions and error table; 4.6 (errors, logging levels); MNT-3; API-01.
- **Build:** Node.js 24 + Express 5 + TypeScript strict, with package versions from DECISIONS A1.1; ESLint + Prettier; config module validating every environment variable; structured logger (ERROR/WARN/INFO, never logging locations, incident text, tokens or passphrases); central error handler returning `{ "error": { "code", "message" } }` with the six 5.3 codes; request validation middleware; base path `/api/v1`; **API-01 `GET /health`**; `Dockerfile` (multi-stage, non-root user); test setup (Vitest + Supertest).
- **Done when:** `npm run dev` serves `/api/v1/health`; unknown routes return 404 `NOT_FOUND`; a thrown error returns 500 `INTERNAL_ERROR` with no stack trace; tests pass.

### B2 · Database schema and data access
- **SRS:** 4.4 data dictionary, ER relationships, normalization, indexes, constraints; retention rules.
- **Build:** migrations for every **server-side** table: users, consents, learned_profile_backups, trusted_contacts, journeys, risk_events, incidents, evidence, incident_shares, emergency_alerts, voice_sessions, security_logs, admin_activity_logs, system_defaults. Requirements:
  - UUID primary keys generated on the phone; `users.id` is the Firebase UID.
  - `ON DELETE CASCADE` from users.
  - `CHECK` constraints for every enum and threshold, E.164 phone numbers, non-empty text evidence, and a contact's user differing from the owner.
  - The indexes listed in 4.4.

  Also: a transaction helper, a repository base using **parameterized queries only**, and a seed for `system_defaults` (values from DECISIONS A5; allowed ranges become CHECK constraints).
- **Done when:** `npm run migrate` and `npm run migrate:down` both work on an empty database; constraint tests prove the CHECK and UNIQUE rules.

### B3 · Authentication, authorization and security logging
- **SRS:** SEC-1, SEC-2, SEC-4, SEC-7, SEC-8, SED-1 to SED-3, CON-5, BR-11, ADR-6.
- **Build:**
  - `TokenVerifier` interface with a Firebase Admin implementation.
  - `requireUser` middleware: verifies the token, loads the user, and rejects suspended accounts.
  - `requireAdmin` middleware: checks the admin custom claim.
  - Ownership helpers.
  - SecurityLog writes for `invalid_token` and `unauthorized_request`, with no request bodies logged.
  - A CLI script `npm run admin:grant -- <email>` that sets the admin claim.
- **Done when:** tests with a fake verifier prove 401 for missing, invalid and expired tokens, 403 for a non-admin on admin routes, and that each is logged once.
- **Needs:** Firebase project and service account key. **Ask the team.**

### B4 · Users, preferences and consent
- **SRS:** API-02 to API-05; FR-50, FR-51, FR-53, FR-57; BR-2 (defaults).
- **Build:** `GET /me` returns the profile, preferences with system defaults applied, and consent. `PUT /me` (profile and device), `PUT /me/preferences`, `PUT /me/consent`. Validation uses the 4.4 units.
- **Done when:** each endpoint's success and error cases are tested, and the defaults from `system_defaults` apply when a user has no own value.

### B5 · Trusted contacts and invites
- **SRS:** API-06 to API-09; FR-26, FR-30, FR-52; BR-17, BR-18; UC-13.
- **Build:**
  - Add or edit a contact (`PUT /contacts/{id}`), returning a **single-use invite code** on create.
  - List and delete contacts.
  - `POST /invites/accept`: links the contact's user and sets the contact active.
  - Errors: 400 own number, 409 already added, 400 own invite, 404 unknown code, 409 code already used.
- **Done when:** the whole invite lifecycle is tested, including two users and every error above.

### B6 · Journey and risk event sync
- **SRS:** API-10, API-11; FR-14, FR-19, FR-21; journey sync is **summary only** (no location trail on the server).
- **Build:** idempotent `PUT /journeys/{id}` and `PUT /risk-events/{id}` (a resend overwrites the same record, BR-13), with an ownership check.
- **Done when:** resending the same body twice leaves one record (REL-5); another user's ID returns 403.

### B7 · Incidents, evidence and sharing
- **SRS:** API-12 to API-17; FR-1 ("I'm safe"), FR-36, FR-38 to FR-41, FR-54; BR-11.
- **Build:**
  - Idempotent incident and evidence sync.
  - On the **first** time an incident's `endedAt` is received, send a "user is safe" push to the contacts selected for SOS sharing.
  - Incident list with its evidence and shares.
  - Share and stop sharing (active contacts only).
  - `GET /shared-incidents` for contacts.
- **Done when:** the "safe" push is sent exactly once (verified with a fake push sender); a contact sees only incidents shared with them; text evidence can't be empty.

### B8 · Emergency alerts
- **SRS:** API-18 to API-21; FR-22 to FR-27; BR-5, BR-6, BR-7; SED-12.
- **Build:**
  - `POST /incidents/{id}/alerts`: sends a push to every active contact with `sosSharing` on, and returns a status per contact. The same `alertId` never sends twice. 400 `NO_SELECTED_CONTACTS` when there's no one to alert.
  - SMS alert status sync (`PUT /emergency-alerts/{id}`).
  - Status list per incident.
  - `GET /emergencies`: for a contact, the active emergencies with the **latest location only** (no text details).
  - The push payload format is recorded in DECISIONS.
- **Done when:** push failures are recorded as `failed` with a reason; idempotency and the "contact sees only latest location" rules are tested.

### B9 · Voice: TURN credentials, sessions and signaling
- **SRS:** API-22, API-23; FR-28, FR-29, FR-31, FR-33; SED-10; PRV-2; Socket.IO events `join`, `offer`, `answer`, `ice-candidate`, `leave`.
- **Build:**
  - Short-lived TURN credentials (coturn's shared-secret REST scheme, lifetime from DECISIONS A5.11; the secret stays on the server).
  - Voice session records, never audio.
  - A Socket.IO server authenticating each connection with the user token. One room per incident; only the incident owner and contacts with `voiceAuthorized` may join.
- **Done when:** socket tests prove an unauthorized user can't join, and two authorized test clients exchange offer, answer and candidates.

### B10 · Learned-profile backup
- **SRS:** API-24 to API-26; FR-58; BR-19; PRV-4; SED-11.
- **Build:** store, fetch and delete the **already-encrypted** backup and its salt. Return 403 when the user's consent has backup off. The server never receives a passphrase or key.
- **Done when:** tests cover upload, download, 404 with no backup, 403 when backup is off, and deletion.

### B11 · Admin API
- **SRS:** API-27 to API-35; PRV-1, CON-15, SED-9, BR-2; accepted admin operations (2.2).
- **Build:**
  - User list with **masked phone numbers** (last 4 digits) and permitted fields only.
  - Suspend and reactivate an account.
  - Delete an account and all its data, including the Firebase account.
  - Health status per component.
  - Totals-only statistics.
  - Security log and admin activity log (last 90 days).
  - Get and set system defaults.
  - An AdminActivityLog entry for **every** admin action.
- **Done when:** a test asserts no admin response contains a location, journey, incident text, contact details or full phone number; every admin write creates an activity log entry.
- **Decide:** how "failed sync requests" are counted for API-31 (DECISIONS B-4; ask the team).

### B12 · Jobs, API documentation and hardening
- **SRS:** AVL-1 (health checks every 5 min), 90-day log retention, MNT-2 (≥ 70 % coverage of business logic), MNT-3 (every endpoint documented).
- **Build:**
  - A scheduler for the 5-minute health checks (API, database, signaling, TURN) and the daily deletion of logs older than 90 days.
  - An OpenAPI 3.1 document covering all 35 endpoints, generated from the validation schemas and served at `/api/v1/docs` in development only.
  - A security pass with the `security-reviewer` agent.
  - A backend section in the README.
- **Done when:** coverage ≥ 70 % on services; the OpenAPI document lists API-01 to API-35; the security review has no open high findings.
- **Milestone:** **backend complete (32 %)**. Tag `v0.3.0-backend`.

---

# Phase 2 · Mobile foundation and enablers (10 %)

**Architecture:** feature-first clean architecture. Each feature has `data/` (repositories, data sources, DTOs), `domain/` (entities, use cases, repository interfaces) and `presentation/` (screens, widgets, state). Shared code lives in `lib/core/`. Platform code (Kotlin and Swift) is reached only through `lib/core/platform/` interfaces.

```
mobile/lib/
  main.dart  app.dart  bootstrap.dart
  core/      config · di · routing · theme · l10n · network · database · sync · platform · permissions · connectivity · errors · widgets
  features/  auth · onboarding · contacts · home · emergency (M1) · alerts (M4) · journey (M3) · incidents (M6) · risk (M2) · voice (M5) · settings
```

### F1 · Flutter project setup
- **Build:**
  - Flutter app for **Android (min API 29, target API 36) and iOS (15+)**.
  - Folder structure as above, state management and DI, routing, lint rules.
  - Environment config through `--dart-define-from-file=env/dev.json`, with `env/dev.example.json` committed.
  - Firebase core set up for both platforms.
  - App ID and bundle ID recorded in DECISIONS.
- **Done when:** the app launches on an Android emulator; the iOS build passes on Codemagic (or the team accepts deferring the first iOS build to the end of F10).
- **Needs:** Firebase Android and iOS app registration files. **Ask the team.**

### F2 · Design system from Figma
- **STOP: ask the team for the final Figma file link before starting.**
- **Build:** design tokens (colours, typography, spacing, radii) and shared widgets taken from the Figma file:
  - buttons: primary black, outline, red emergency, green "I'm safe"
  - text fields
  - status chips (icon + text + colour)
  - header
  - bottom navigation (Home, Journey, Contacts, Incidents, Settings)
  - dialogs, list rows, switches and banners

  Colours: white base, jet black accent, red **only** for SOS / Hold to talk / I need help, green **only** for "I'm safe".
- **Done when:** a widget gallery screen (development builds only) shows every shared widget, matching Figma.

### F3 · Localization scaffold
- **SRS:** UI-6.
- **Build:** Flutter localization with English and Urdu files; **every** user-facing string comes from them from now on; right-to-left layout works when Urdu is selected. Full Urdu translations are finished in P3.
- **Done when:** switching the locale to Urdu flips the layout, and no string literal appears in widget code (lint rule or review check).

### F4 · Encrypted local database
- **SRS:** CON-2, FR-37, ADR-3, SED-6; 4.4 device-side entities.
- **Build:** drift with SQLCipher via the `sqlite3` package's SQLCipher source. The database key is generated on first run and kept in secure storage (Keystore / Keychain). Tables: user cache, consent, trusted contacts, journeys, journey locations, risk events, incidents, evidence, incident shares, emergency alerts, queued operations, learned profile. Also the 30-day journey-location cleanup.
- **Done when:** a test proves the database file can't be opened without the key; migrations run on a fresh install.

### F5 · Network layer, connectivity and sync queue (M7 core)
- **SRS:** FR-42, FR-43, FR-44, FR-45, FR-48; BR-13; REL-2, REL-4, REL-5.
- **Build:**
  - An API client that adds the Firebase ID token and maps 5.3 error codes to typed failures.
  - A connectivity monitor.
  - A **persistent operation queue**: priority (emergency first), growing retry waits, idempotent PUT with phone-generated IDs, and automatic processing when connectivity returns.
- **Done when:** tests show queued operations survive an app restart, run emergency-first when connectivity returns, and create no duplicates on resend.

### F6 · Account screens (enabler)
- **SRS:** FR-53, UC-01; SCR-01 to SCR-06.
- **Build:** Welcome, Sign up, Verify your email, Sign in, Reset password and Profile, following Figma. Sign-in errors never reveal which field was wrong. The user stays signed in so offline functions keep working.
- **Done when:** a new user can register, verify, sign in and save their profile; `PUT /me` is called with device details.

### F7 · Mandatory onboarding and App blocked (enabler)
- **SRS:** FR-50, FR-55, BR-16, UC-01 flow 5a, UC-14 E1; SCR-07, SCR-08.
- **Build:**
  - The seven onboarding items: location "Allow all the time", contacts, SMS, notifications, microphone, battery optimization off, and "Pause app activity if unused" off. Android settings use Kotlin platform code where no plugin covers them.
  - Continue enabled only when all seven are done.
  - A check on every app open and return to the foreground; App blocked when an item is off, deferred until an active emergency or journey ends.
- **Done when:** turning any permission off in phone settings blocks the app on return, and restoring it unblocks the app.

### F8 · Push notifications
- **SRS:** FR-22 (receiving side), SI-2, CI-4.
- **Build:** FCM token registration and refresh (sent through `PUT /me`); foreground, background and terminated-state handlers; routing the user to the right screen from a notification. The payload format matches B8.
- **Done when:** a push sent from the backend reaches a real Android phone in all three app states.
- **Needs:** two Android phones with SIM cards. For iOS: Apple Developer membership and an APNs key in Firebase (**ask the team when the iOS check is reached**).

### F9 · Trusted contacts (enabler)
- **SRS:** FR-26, FR-30, FR-52, FR-57; BR-6, BR-17, BR-18; UC-13; SCR-16 to SCR-19.
- **Build:**
  - Contact list with statuses.
  - Add from phone contacts and send the **SMS invite** through on-device SMS.
  - Contact details with the SOS alerts and SOS voice switches.
  - Remove a contact.
  - Invitations screen with Accept (the contact's side).
  - Offline changes go through the queue.
- **Done when:** on two phones, user A invites B by SMS, B accepts, and A sees B as Active.

### F10 · Home shell
- **SRS:** FR-49 (connection status), USE-1; SCR-09 layout.
- **Build:** Home screen with the connection chip, a placeholder for the SOS button (wired up in E1), the journey card, and the bottom navigation working across all tabs (unbuilt tabs show an empty state).
- **Done when:** navigation follows the 4.5 navigation flow for every built screen.
- **Milestone:** foundation complete (42 %). Run the first **iOS build on Codemagic** here if it hasn't run yet.

---

# Phase 3 · M1 Emergency Activation (6 %)

### E1 · Manual SOS and the emergency state
- **SRS:** FR-1, FR-36, FR-37; BR-1 (SOS goes **straight** to the emergency, no safety check first); PER-1 (≤ 2 s, 95 %); USE-1, USE-2; REL-1.
- **Build:** SOS button with **press and hold for 2 seconds** and visible hold progress. The emergency state machine follows Figure 4.8: Normal, Safety Check Pending, Emergency Active, Ended. Activation creates an Incident (trigger `manual`) with location evidence on the phone and queues its sync. It hands over to M4 through an interface (`EmergencyCommunicator`).
- **Done when:** a timed test shows activation → emergency state in ≤ 2 s; the incident exists offline; the state survives an app restart.

### E2 · Emergency active screen and "I'm safe"
- **SRS:** FR-1 (end with "I'm safe" + confirm), FR-27 (shows alert status), UC-02 flow 6b; SCR-13, SCR-15.
- **Build:**
  - Emergency active screen: start time, connection status, location card, alert status per contact. Hold to talk (M5) and Add details (M6) are **not shown until their module is built** (one switch per module in `core/config`), so the checkpoint shows only working controls.
  - "I'm safe" with a confirmation dialog.
  - Confirming ends the emergency, records `endedAt`, and tells contacts (push through the backend, or SMS when offline).
  - Cancel keeps the emergency active.
- **Done when:** ending an emergency records `endedAt` once and triggers the "safe" message on both the online and offline paths.

### E3 · Safety check and escalation
- **SRS:** FR-4, FR-5, FR-6; BR-1; UC-07; SCR-12; RiskEvent (reasons `risk_threshold`, `route_deviation`, `journey_delay`).
- **Build:**
  - A safety-check service other modules call with a reason.
  - A full-screen dialog with a countdown taken from the user's preference.
  - "I'm safe" records a `safe` outcome, and monitoring continues.
  - "I need help" escalates to the emergency.
  - No answer before the timer ends escalates automatically (alert generated within 3 s, PER-4).
  - Every outcome is stored as a RiskEvent and synced (API-11).
- **Done when:** unit tests cover all three outcomes and the timer; a check started while the app is in the background still escalates on timeout.

### E4 · Hardware SOS (Android)
- **SRS:** FR-2; DEP-4; SCR-27 (on/off switch); 2.3 HI-2.
- **Build:** Kotlin code detecting the power-button pattern from DECISIONS A5.9 (seen as screen on/off events) while the feature is on, starting the same workflow as E1 (trigger `hardware`). A simple on/off switch in Safety settings. On iOS the switch is hidden (development note in `CLAUDE.md`; not stated in the SRS).
- **Done when:** the pattern starts an emergency on a real Android phone with the screen locked; it does nothing when the switch is off.

### E5 · Discreet activation
- **SRS:** FR-3, UC-02 flow 2a.
- **STOP: the discreet action is not defined in the SRS. Ask the team which action to implement before building (DECISIONS B-1).** Record the answer in DECISIONS (it also completes FR-3 in the SRS).
- **Decided (D-038):** a quick triple tap on the greeting on Home (3 taps within 1.5 s) starts the emergency quietly; SCR-13 shows when the user next comes back to the app, restarts it, or starts an SOS another way.
- **Done when:** the chosen action starts the emergency with minimal visible indication.

---

# Phase 4 · M4 Emergency Communication (6 %)

### C1 · Alert orchestration
- **SRS:** FR-22, FR-23, FR-26; BR-5 (push with internet, SMS without), BR-6 (only contacts selected for SOS sharing), BR-7.
- **Build:** an `EmergencyCommunicator` implementation that picks the channel from connectivity, creates one EmergencyAlert per selected active contact, and keeps going if one channel fails. Each channel is behind an interface (`PushAlertChannel`, `SmsAlertChannel`).
- **Done when:** unit tests cover online, offline-with-SMS and no-channel (queued) cases.

### C2 · Push alerts and the contact's emergency screen
- **SRS:** FR-22, FR-24; API-18, API-21; SCR-20.
- **Build:** call API-18 with the alert ID and location. On the contact's phone, the push opens "Emergency alert received" with the map, the latest location and its time, refreshed while the screen is open (API-21). Hold to talk is not shown until M5 is built.
- **Done when:** on two real phones, A's SOS opens B's emergency screen with A's location in under the time measured in the test log.

### C3 · SMS fallback
- **SRS:** FR-23; CI-5 (coordinates + Google Maps link, in the user's language); HI-4; DEP-5.
- **Build:**
  - Android: Kotlin `SmsManager` through a platform channel, sending automatically, with sent and delivered results.
  - iOS: Swift message composer (the user taps send; development note only).
  - Message text from localization files.
  - Status recorded and synced with API-19 when the phone is back online.
- **Done when:** with mobile data and Wi-Fi off, an SOS sends an SMS whose link opens the right spot in Google Maps.

### C4 · Retry and alert status
- **SRS:** FR-25, FR-27; REL-4; SED-12.
- **Build:** failed alerts move to `retrying` with growing waits until they succeed; statuses (pending, successful, failed, retrying) show per contact on the Emergency active screen.
- **Done when:** cutting the network mid-alert ends in `successful` after reconnection, with no duplicate alert.

### C5 · Emergency location sharing
- **SRS:** FR-24, FR-36; SEC-6 (location only during an emergency, only to selected contacts); PRV-3.
- **Build:** during an active emergency, record location evidence at the interval in DECISIONS A5.7 and sync it (API-13), so contacts see the latest location. Stop when the emergency ends. When location is unavailable, send the last known location and mark it as such.
- **Done when:** the contact's screen updates while the emergency runs, and no location is recorded or sent after it ends.

---

# Phase 5 · M3 Smart Journey Monitoring (6 %)

### J1 · Map and destination
- **SRS:** FR-13; SCR-10; 5.2 (Mapbox).
- **Needs:** Mapbox account and token. **Ask the team.**
- **Decide (DECISIONS B-3, ask the team):** destination search needs Mapbox's geocoding/search API, which 5.2 doesn't list yet. Use it (Mapbox stays the only map provider), or let the user pick the destination on the map.
- **Build:** Start journey screen with destination search, the map and the route preview.
- **Done when:** a destination can be chosen and shown on the map.

### J2 · Route at journey start
- **SRS:** FR-13, FR-17; ADR-9 (route fetched at start, stored on the phone; no offline route calculation); driving profile only.
- **Build:** Directions API call with the driving profile; store the route and its expected arrival time on the phone. Without internet the journey does not start and the user is told to connect (USE-6).
- **Done when:** a started journey has its route stored locally; airplane mode at start shows the recovery message.

### J3 · Location tracking during a journey
- **SRS:** FR-15, FR-20; PER-2 (≤ 30 s interval); ADR-13 (Android foreground service with an ongoing notification); UI-5.
- **Build:** a foreground location service while a journey is active (the app's own Kotlin foreground service from E4, with the `location` type added; DECISIONS A3.13, D-037), at the interval in DECISIONS A5.6; location points stored on the phone (never synced, journey sync is summary only); continues offline and across app restarts.
- **Done when:** a 15-minute real or simulated journey stores points at ≤ 30 s intervals with the screen off, and a safety check started during the journey escalates on time while other apps are in front (D-036: without the service, Android freezes the app and its timer).

### J4 · Deviation, ETA and delay detection
- **SRS:** FR-16 (evaluate within 2 s, PER-3), FR-17, FR-18, FR-19; BR-1 (anomalies start a safety check, not an emergency).
- **Build:**
  - Point-to-route distance against the user's deviation threshold; a deviation needs the confirmation rule in DECISIONS A5.5, so a single GPS reading never counts (FR-16).
  - ETA updated from progress.
  - Delay compared with the user's delay threshold.
  - On an anomaly, start a safety check (E3) with reason `route_deviation` or `journey_delay`.
- **Done when:** unit tests cover the geometry and threshold logic with recorded GPS traces; a simulated off-route trace starts exactly one safety check.

### J5 · Active journey screen, ending and sync
- **SRS:** FR-14, FR-20, FR-21; API-10, API-11; SCR-11.
- **Build:** map with the route and position, On route / Off route chip, arrival time, distance left, offline banner, End journey, and the small SOS button. Ending syncs the journey summary and its risk events.
- **Done when:** a journey made offline syncs its summary automatically when internet returns.

### J6 · Module tests and polish
- **Build:** widget tests for SCR-10 to SCR-12; an integration test for start → deviation → safety check → timeout → emergency; performance check against PER-1, PER-2 and PER-3, with results saved in `docs/test-results/`.
- **Done when:** all tests pass on an Android phone; the iOS build passes on Codemagic.

---

## ✅ CHECKPOINT · 60 %

**Must be true:**
1. **Backend complete:** B1–B12 done; all 35 endpoints and the signaling server pass their tests; OpenAPI document complete.
2. **Mobile:** F1–F10, E1–E5, C1–C5 and J1–J6 done, working on **Android phones** and building for **iOS** through Codemagic.
3. Everything uses the **real backend, real Firebase and real devices**: no mock data in the app.

**Demo script (two phones: A = safety user, B = trusted contact):**
1. A and B sign in; onboarding is complete; A has invited B by SMS and B has accepted.
2. A starts a journey; the driving route appears and monitoring runs with the notification showing.
3. A leaves the route; the safety check appears; A doesn't answer; the emergency starts.
4. B gets a push alert and sees A's live location on the map.
5. A turns mobile data off and presses SOS again (new emergency); B receives an **SMS with a Google Maps link**.
6. A turns data back on; queued items sync; alert statuses update.
7. A selects **"I'm safe"** and confirms; B is told A is safe.

**Then:** tag `v0.6.0-checkpoint`, record the demo in `docs/test-results/checkpoint.md`, and update the README status.

---

# Phase 6 · M6 Evidence and Incidents (6 %)

### I1 · Incident list and details
- **SRS:** FR-37, FR-39, FR-41; UC-11, UC-12; SCR-22, SCR-23.
- **Build:** Mine tab with sync status; incident details with map, details and shared-with list; restore of synced incidents on a new phone (API-14).

### I2 · Add details
- **SRS:** FR-38; SCR-24.
- **STOP: photo evidence is an open decision (DECISIONS B-2).** The SRS FR-38 says typed text only, but Scope mentions captured photos. Ask the team: text only, or photos too (and if so, gallery-only or camera)? Record the decision.
- **Build:** typed details (and photos only if approved), saved offline and synced.

### I3 · Sharing and the privacy overview
- **SRS:** FR-40, FR-54; SCR-21, SCR-25, SCR-28.
- **Build:** share an incident with selected active contacts; Shared with you tab; Privacy screen listing every share with Stop sharing.

### I4 · Tests
- **Done when:** an incident made offline appears on a second phone after sign-in; stopping sharing removes the contact's access.

---

# Phase 7 · M2 Risk Detection and profile backup (8 %)

### R1 · Rule-based risk scoring
- **SRS:** FR-7 to FR-12; BR-12; ADR-12.
- **Build:** time-of-day, location-familiarity, movement and inactivity indicators combined into a risk state with a configured threshold (numbers proposed to and approved by the team first, DECISIONS B-9); on the threshold, start a safety check with reason `risk_threshold`. Runs only during an active journey.

### R2 · On-device learning of the user's patterns
- **SRS:** FR-8, FR-9, FR-10; LearnedProfile (4.4); ADR-12 (logic shipped in the app, never trained on user data on a server).
- **Build:** learn familiar places and routines from the user's own journeys on the phone; combine with R1; rule-based scoring covers the learning period. Record the method in DECISIONS (it feeds SRS 5.1 Algorithms).

### R3 · Low battery
- **SRS:** FR-46, FR-47.
- **Build:** at the user's low-battery level (default 15 %), pause pattern learning (rule-based scoring keeps running) and refresh the map less often. Nothing safety-critical is reduced.

### R4 · Learned-profile backup and restore
- **SRS:** FR-58; BR-19; PRV-4; SCR-29; UC-01 5b, UC-14 3b/3c.
- **Build:** passphrase-based key derivation and encryption **on the phone** (algorithm and parameters from DECISIONS A5.12); upload, download, restore and delete through API-24 to API-26; a wrong passphrase fails safely.

### R5 · Tests
- **Done when:** a trace of an unfamiliar place at an unusual time raises the risk state above the threshold; the backup can't be read on the server; restore works on a second phone with the right passphrase only.

---

# Phase 8 · M5 SOS Voice (7 %)

### V1 · Signaling client and TURN
- **SRS:** FR-28, FR-29; API-22, API-23; SI-5, SI-6.
- **Build:** Socket.IO client with the user token; fetch TURN credentials; create the WebRTC peer connection through coturn.

### V2 · Push-to-talk screen
- **SRS:** FR-32; SCR-14; PRV-2 (never recorded).
- **Build:** hold to talk (microphone track on), release to listen; participant list with status.

### V3 · Automatic joining and failure handling
- **SRS:** FR-30, FR-31, FR-33, FR-34, FR-35.
- **Build:** authorized contacts join automatically from the emergency alert; connection state shown; on failure, report it and start the communication fallback (alerts and SMS keep working).

### V4 · Tests
- **Done when:** two phones on different networks talk through TURN; a dropped connection triggers the fallback.

---

# Phase 9 · M7 completion, Settings and Language (5 %)

### P1 · Operational status and recovery
- **SRS:** FR-49, FR-48, REL-6, BR-14.
- **Build:** full status indicators (connection, sync, battery mode); a non-essential failure never ends an emergency.

### P2 · Settings screens
- **SRS:** FR-51, FR-53, FR-57; SCR-26, SCR-27.
- **Build:** Settings, Safety settings (all thresholds), Profile, and sign out.

### P3 · Urdu translation
- **SRS:** UI-6; SCR-30.
- **Build:** complete Urdu strings (including SMS text), right-to-left checks on every screen, and the Language screen.

### P4 · Tests
- **Done when:** every screen renders correctly in English and Urdu.

---

# Phase 10 · Admin dashboard (7 %)

**STOP: no admin screens exist in Figma (DECISIONS B-5).** Ask the team whether to design them in Figma first or build a clean, consistent layout directly. Admin FRs and use cases are also missing from the SRS (left out on purpose). Record what is built so they can be written afterwards.

### A1 · Setup and admin sign-in
- **Build:** React + Vite + TypeScript, the Firebase JS SDK; sign in, check the admin claim, refuse non-admins; environment through `VITE_*` variables.

### A2 · User management
- **SRS:** API-27 to API-29; PRV-1.
- **Build:** user list with search and masked phone numbers; suspend, reactivate, delete (with confirmation).

### A3 · Health and statistics
- **SRS:** API-30, API-31; AVL-1.
- **Build:** component status and totals-only statistics with a date range.

### A4 · Logs and default settings
- **SRS:** API-32 to API-35; BR-2; SEC-8.
- **Build:** security log, admin activity log, and the default settings editor.

### A5 · Tests
- **SRS:** CMP-3 (Chrome, Edge, Firefox, Safari).
- **Done when:** the four browsers pass the admin checklist; no screen shows restricted data.

---

# Phase 11 · Deployment and iOS release (4 %)

**STOP: needs the cloud provider, domain name and certificate decision from the team** (open items in DECISIONS Section B).

### D1 · Production server
- **SRS:** 5.5; ADR-10, ADR-14, ADR-15; deployment view (4.2).
- **Build:** production Docker Compose (Nginx, backend, PostgreSQL 18, coturn); Nginx with HTTPS, the admin dashboard and Socket.IO forwarding; PostgreSQL on the internal network only; secrets only as server environment variables.
- **From the B12 security review (DECISIONS D-021):**
  - Nginx `limit_req` per IP in front of the API and Socket.IO.
  - coturn with `--denied-peer-ip` for the private, loopback and link-local ranges (IPv4 and IPv6), `--no-multicast-peers`, `--no-cli`, `--user-quota` and `--total-quota`.
  - The TURN shared secret read from an env file, not passed as a command argument.

### D2 · Deployment, rollback and backups
- **Build:** deploy script (backup → pull tagged release → migrate → restart → health check); rollback to the previous image tag; daily database backup, kept 7 days with a copy off the VM, plus a backup before every deployment (SRS 5.5).

### D3 · Monitoring
- **Build:** the 5-minute health checks running in production and visible on the admin dashboard; container auto-restart.

### D4 · Mobile release builds
- **Build:** a signed Android APK for the test phones (not published on Google Play); iOS through Codemagic and TestFlight.
- **Needs:** Apple Developer membership and a Codemagic account. **Ask the team.**

### D5 · Production smoke test
- **Done when:** the checkpoint demo script passes against production, and SOS voice works through the production TURN server.

---

# Phase 12 · Final testing and SRS handoff (3 %)

### Q1 · Full test run
- **Build:** all automated suites; manual runs of the business-rule and non-functional tests (PER, REL, SEC, USE) with measured results saved in `docs/test-results/`.

### Q2 · Screenshots and traceability
- **Build:** screenshots of the real app for SRS 5.4; generate the traceability data (requirement → code → test) from test names.

### Q3 · SRS handoff
- **Build:** compile `docs/DECISIONS.md` Section C into SRS-ready text for every section in Section D; hand it to the team.
- **Done when:** every Section D item has its input ready. **Project at 100 %.**
