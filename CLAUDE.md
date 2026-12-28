# CLAUDE.md: read this first, every session

You are building the **AI-Enabled Intelligent Personal Safety & Threat Detection System** (FYP, BSSE, Air University). This file is the single source of truth for **where the work stands**. It is kept short on purpose: **do not re-read the whole project to find your place.**

---

## 1. Session protocol (saves tokens)

1. Read **this file only**. Go to **§9 Progress**: the **▶ NEXT STEP** line tells you what to do.
2. Open `docs/DEVELOPMENT_PLAN.md` **only at that step's heading** (search for `### <ID>`, e.g. `### B4`). Do not read the other steps.
3. Look up any requirement ID (FR-, BR-, UC-, API-, SED-, SEC-, PER-, SCR-...) with a search in `docs/srs/SRS.md`. **Never read the SRS file whole.**
4. Check `docs/DECISIONS.md` Sections A and B for anything the step needs. **If it is Proposed or Open, stop and ask** (§6).
5. Read only the source files the step touches. Use search and the code map in §8 instead of opening folders one by one.
6. Build the step, then meet the **Definition of Done** (top of `docs/DEVELOPMENT_PLAN.md`): lint clean, tests passing, no hardcoding, decisions recorded.
7. Before ending the session, update this file:
   - tick the step;
   - move **▶ NEXT STEP**;
   - update the progress %;
   - add a 2–3 line entry to §10 (keep only the latest 5; move older ones to `docs/SESSION_LOG.md`).
8. Commit with a Conventional Commit message ending in the step ID, e.g. `feat(backend): add contacts module [B5]`.
9. End the reply with this report, after updating this file so the two match. Use it after every finished step, and also when a step is blocked (`STEP BLOCKED: <step ID and name>`):
   ```
   ---
   STEP DONE: <step ID and name>
   PROGRESS: <overall %> overall · <% left> left to the 60% checkpoint
   NEXT STEP: <step ID and name>
   NEEDS FROM ME: <each account, file, link or decision needed before the next step, and where to get it> or "Nothing"
   PAUSED: iOS (Android only for now)
   ---
   ```
   The % comes from the phase weights in `docs/DEVELOPMENT_PLAN.md`. Anything needed from the user is asked **before** a step starts, never halfway through it.

If a session ends halfway through a step, write **"IN PROGRESS: <what is done> / <what is left>"** under the step in §9, so the next session continues from there.

---

## 2. The project in one paragraph

A mobile personal-safety app for **Android and iOS** (Flutter), with a backend (Node.js 24 + Express 5 + TypeScript, PostgreSQL 18, Socket.IO 4) and a web admin dashboard (React + Vite + TypeScript). The app works **offline-first**. SOS, safety checks, journey monitoring and SMS fallback run on the phone. The backend handles push alerts (FCM), sync, voice signaling (WebRTC through coturn) and admin functions. The app has eight modules, M1–M8 (see `README.md`). Requirements live in `docs/srs/SRS.md`. The **60 % checkpoint** is the complete backend plus **M1, M4 and M3** working end to end.

---

## 3. Locked technology stack: never change without asking the team

| Area | Choice |
|---|---|
| Mobile app | Flutter (Dart); Android 10–16 (API 29–36), iOS 15+ |
| On-device database | drift + SQLCipher (`sqlite3` package with `source: sqlcipher`) |
| Backend | Node.js 24 LTS + Express 5, TypeScript: **one service** with REST API, Socket.IO signaling and admin API |
| Server database | PostgreSQL 18 |
| Auth | Firebase Authentication: email + password, email verification; admin role = Firebase custom claim |
| Push | Firebase Cloud Messaging (firebase-admin on the server) |
| Voice | flutter_webrtc + coturn (TURN), signaling over Socket.IO 4 |
| SMS fallback | On-device SMS (no SMS gateway) |
| Maps | Mapbox Maps SDK for Flutter + Directions API, **driving profile only** |
| Admin dashboard | React + Vite + TypeScript, English only |
| Hosting | Single Linux VM, Docker Compose: Nginx, backend, PostgreSQL, coturn |
| Tools | VS Code + Claude Code; Android SDK and emulators via Android Studio; Codemagic for iOS builds |

**Package versions:** start from SRS 5.2 (see DECISIONS A1.1). **No new dependency** unless it is listed in DECISIONS Section A as Confirmed; otherwise ask.

---

## 4. Agreed behaviour that overrides older SRS text

Where the SRS text differs, **these win**. The SRS will be corrected afterwards (DECISIONS Section D2).

1. **SOS (manual, hardware, discreet) goes straight to the emergency.** There is no safety check first. Safety checks come **only** from risk detection and journey anomalies (BR-1).
2. **A high-risk condition always starts a safety check first**, never the emergency directly (FR-4 wording is to be fixed).
3. **Manual SOS = press and hold for 2 seconds.**
4. **Ending an emergency:** "I'm safe" → confirm → `endedAt` set once → contacts selected for SOS sharing are told the user is safe (push through the backend, or SMS when offline). Cancel keeps the emergency active.
5. **Safety check outcomes:** safe, help requested, no response (no response → escalate). Stored as a RiskEvent with reason `risk_threshold` / `route_deviation` / `journey_delay`.
6. **Journey sync is summary only** (destination, start and end times, status, safety-check outcomes). The **location trail stays on the phone** and is deleted 30 days after the journey ends.
7. **Incident details are typed text only** until DECISIONS B-2 is answered.
8. **Trusted contacts** must install the app, sign in and accept an SMS invite; a contact is active only after accepting. Alerts go only to active contacts with SOS sharing on.
9. **Learned profile** stays on the phone. The optional backup is encrypted **on the phone** with the user's passphrase; the server never sees the passphrase or key (FR-58, BR-19).
10. **Admins never see** locations, journeys, incident text, contact details, voice or full phone numbers (last 4 digits only). Every admin action is logged.
11. **Account deletion is admin-only**; there is no data export. *Development note (not in the SRS):* when the backend reports that the account no longer exists, the app clears its local database.
12. **Logs:** ERROR/WARN/INFO only; never locations, incident text, passwords, tokens or passphrases. Security and admin logs are deleted after 90 days. SecurityLog types: `invalid_token`, `unauthorized_request`.
13. **Formats:** phone numbers E.164; timestamps ISO 8601 UTC; distances in metres; times in seconds or minutes; battery in %.
14. **API conventions (SRS 5.3):** base `/api/v1`; JSON; errors `{ "error": { "code", "message" } }` with codes `VALIDATION_FAILED`, `UNAUTHENTICATED`, `FORBIDDEN`, `NOT_FOUND`, `CONFLICT`, `INTERNAL_ERROR`. Sync uses **PUT with IDs generated on the phone** (idempotent, BR-13).
15. **Colours:** white base; jet black accent; **red only** for SOS, Hold to talk and "I need help"; **green only** for "I'm safe".
16. **Languages:** app in English and Urdu (RTL); SMS text in the user's language; admin dashboard in English.

---

## 5. Engineering rules (we present this code; it must be clean)

**Architecture**
- **Backend:** each feature module follows `routes → controller → service → repository`, with `schemas` for validation.
  - Services hold the business rules.
  - Repositories hold the SQL.
  - Controllers only translate HTTP.
  - External services (Firebase, FCM, TURN, clock, ID generator) sit behind interfaces in `src/integrations/` and are injected through `src/container.ts`.
  - A module never imports another module's repository; it calls that module's service.
- **Mobile:** feature-first clean architecture: `data / domain / presentation` per feature, shared code in `lib/core/`.
  - Widgets contain no business logic.
  - Kotlin and Swift code is reached only through interfaces in `lib/core/platform/`.
- **SOLID**, small single-purpose functions, composition over inheritance, dependency injection everywhere.

**No hardcoding**
- **Secrets** only in environment variables (`.env`, never committed). Each app keeps an example file with placeholders.
- **URLs, ports, keys:** read from config (`backend/src/config`, `mobile/env/*.json` via `--dart-define-from-file`, `admin` `VITE_*`). Config is validated at start-up, and the app fails fast on a missing value.
- **Thresholds and defaults:** come from user preferences or `system_defaults`, never from literals in logic. Fixed technical constants go in one named constants file per app, with a comment citing the SRS ID.
- **User-facing text:** only from the localization files (mobile) or one strings module (admin).
- **Colours, spacing, typography:** only from theme tokens.
- **No magic numbers or strings:** use enums or constants for statuses, event names, error codes and routes.

**Code quality**
- TypeScript `strict`; Dart null-safety with strict analysis; **zero lint warnings**.
- Clear names (no abbreviations except the SRS's own IDs). No dead code, no commented-out code, no `console.log`/`print`.
- Errors are typed and handled at the boundary; never swallow an error silently.
- SQL is **parameterized only**; validate every request body, parameter and query.
- Each **TODO** must carry a step ID (`// TODO(J4): ...`).

**Tests**
- Every service and use case has unit tests. Every endpoint has success and error tests.
- **Test names include the requirement ID**, e.g. `API-09 rejects an already-used invite (409)`. The traceability matrix is built from these.
- Use fakes for Firebase, FCM, SMS and location; there are no real network calls in unit tests.

**Scope**
- Build **only what the SRS and this file describe**. No extra features, settings or screens.
- The team said: *"don't complicate things or add extra functionality; we also have to give a viva."*

**Git**
- Conventional Commits; one step can be several commits, each ending with the step ID.
- Never commit secrets, `.env`, `google-services.json` or `GoogleService-Info.plist` (they come from the team).

---

## 6. STOP and ask the user (never assume)

Stop and ask before continuing when:
- **An account, key or file is needed** that you don't have. Say which step needs it and why. See the table in `docs/DEVELOPMENT_PLAN.md` → *Accounts, tools and hardware*.
  - Git host (S1)
  - Firebase project and service account (B3)
  - Firebase app files (F1)
  - **Figma file link (F2)**
  - test phones (F8)
  - Mapbox token (J1)
  - Apple Developer membership and APNs key, Codemagic (iOS checks, D4): **paused** until iOS resumes (D-034)
  - cloud VM, domain and certificate (D1)
- **A decision is Proposed or Open** in DECISIONS Sections A/B. In particular:
  - FR-3 discreet action (E5)
  - photo evidence (I2)
  - destination search (J1)
  - failed-sync metric (B11)
  - admin screen designs (A1)
  - risk-scoring numbers (R1)
- **The SRS is unclear or contradicts this file**, and §4 doesn't settle it.
- **A change would alter the stack, add a dependency, add a feature or change an API contract** in SRS 5.3.
- **Something can't be done as the SRS says on a platform.** Explain the options and let the team choose.

When asking, give the options and your recommendation in two or three lines, then wait.

---

## 7. Development-only notes (do NOT write these into the SRS)

iOS limitations agreed with the team. Apply them in code, but the SRS doesn't mention them:
- **SMS on iOS** cannot be sent automatically. The app opens a pre-filled message that the user taps to send.
- **Hardware (power-button) SOS is Android only.** Hide the switch on iOS.
- **iOS background limits:** journey and risk monitoring need "Always" location, and background running can be less reliable.
- **iOS push and TestFlight** need the paid Apple Developer Program and an APNs key in Firebase.

Other notes:
- The team mainly develops and tests on **Android**.
- **iOS is paused (D-034): Android only until the user says to resume iOS.**
  - iOS stays in scope. Never delete `ios/`, and never remove iOS from a document or the SRS.
  - Skip iOS-only work: Firebase iOS setup, `GoogleService-Info.plist`, the APNs key, Codemagic builds (the plan's iOS checks at F10, J6, V4, D4) and new iOS platform code (for example the Swift composer in C3).
  - A step is done when its Android part is done. Add each skipped iOS item to **"Paused: iOS (resume when told)"** in §9.
  - Keep the code cross-platform. Shared Dart code never depends on Android-only code, and platform code stays behind `lib/core/platform/` interfaces, so iOS can be added later without rewriting anything.
  - When iOS resumes, keep the iOS build passing on Codemagic at the end of J6, V4 and D4.

---

## 8. Code map and commands (fill in as parts are built)

| Path | What | Run |
|---|---|---|
| `infra/` | Docker Compose (dev: PostgreSQL 18 on 127.0.0.1:5433 + coturn on 3478); settings in `infra/.env` | first `cp .env.example .env`, then `docker compose up -d --wait` |
| `backend/` | API + Socket.IO; settings in `backend/.env` (DB URLs use the `infra/.env` user and password; `TURN_SHARED_SECRET` is the `infra/.env` value; `ADMIN_DASHBOARD_ORIGIN` is the admin dashboard address for CORS) | first `cp .env.example .env`, then `npm run migrate` · `npm run dev` · `npm test` (unit + database tests; needs the infra PostgreSQL) · `npm run test:coverage` (what CI runs; fails below 70 % of service lines, MNT-2) · `npm run lint` (typecheck + ESLint + Prettier) · `npm run format` · `npm run migrate:down` (reverts the latest migration) |
| `mobile/` | Flutter app **PINGO** (`com.fyp.safetysystem`), Flutter 3.50.2 (D-024); settings in `mobile/env/dev.json` (`API_BASE_URL`; `10.0.2.2` is this computer seen from the emulator; `MAPBOX_ACCESS_TOKEN`: the team's Mapbox public token, `pk.` only) | first `cp env/dev.example.json env/dev.json`, then `flutter run --dart-define-from-file=env/dev.json` · widget gallery (debug builds only): add `--route /dev/widgets` · `flutter test` · on a phone or emulator (about 4 min, figures in `build/integration_response_data.json`): `flutter drive --driver=test_driver/integration_test.dart --target=integration_test/journey_flow_test.dart -d <device>` · `flutter analyze` · `dart format lib test integration_test test_driver` · `dart run build_runner build` (after changing a table; commit the regenerated `app_database.g.dart`, CI checks it) |
| `admin/` | Admin dashboard | `npm run dev` · `npm test` |
| `.github/workflows/ci.yml` | CI: repository checks, then lint + tests per app once it exists | runs on every PR and push to `main` |
| `.githooks/commit-msg` | Commit message rule `<type>(<scope>): <text> [<step ID>]` | once per clone: `git config core.hooksPath .githooks` |

*(Add key files here as they are created, one line each.)*

- `backend/src/server.ts`: entry point (loads config, starts, then starts the jobs; on SIGTERM stops the jobs first) · `src/app.ts`: Express app (helmet, JSON; routers in 3 groups: public; user behind the failed-sync counter and `requireUser`; `/admin` behind CORS for `ADMIN_DASHBOARD_ORIGIN` and `requireAdmin`; 404; security event handler; error handler) · `src/container.ts`: composition root (`createServices(database, integrations)`, `createPublicRouters(services, nodeEnvironment)`: health, plus the API docs in development, `createUserRouters(services)`, `createAdminRouters(services)`, `createContainer`: health probes, Firebase sign-in accounts, scheduled jobs)
- `backend/src/config/`: `config.ts` env schema (fails fast) · `constants.ts` base path, routes, admin routes, admin claim, E.164 pattern, A5 preference ranges, text limits, admin page size, masked phone, 90-day log window, health check timeout, redacted log fields, job schedules (`JobSchedule`, UTC)
- `backend/src/core/`: `errors/` (AppError, 5.3 codes, messages) · `http/` (error handler, 404, `validateRequest(schema, handler)`, HTTP status, `failed-sync-counter.ts`: counts PUTs answered 4xx/5xx, D-020) · `logging/logger.ts` (pino; ERROR/WARN/INFO; redaction) · `time-period.ts` (`TimePeriod`, `LogPageQuery`)
- `backend/src/core/auth/`: `authentication.ts` (`requireUser`, `requireAdmin`) · `signed-in-user.ts` (`getSignedInUser(request)` in controllers) · `ownership.ts` (`assertOwnedBy`, `assertNewOrOwnedBy`, `assertSyncedAndOwnedBy`) · `security-event*.ts` (every 401/403 → one SecurityLog row)
- `backend/src/core/validation/request-fields.ts`: shared zod fields (`e164PhoneNumber`, `utcTimestamp`, `latitude`, `longitude`, `accuracyMeters`, `LOCATION_FIELDS`, `requiredText`, `integerInRange`, `noParams`, `noQuery`, `safetyPreferences`)
- `backend/src/integrations/`: `auth/token-verifier.ts`, `auth/sign-in-accounts.ts` (interfaces) · `firebase/` (app from the key file, token verifier, admin role, sign-in account deletion, `grant-admin.ts` CLI: `npm run admin:grant -- <email>`) · `invite-codes/` (`InviteCodeGenerator`, random A5.10 codes) · `push/push-sender.ts` (`PushSender`, `PushEvent`) with `firebase/fcm-push-sender.ts` (data pushes to the phone's installation ID, `fid:`, D-030) · `scheduler/` (`JobScheduler`, `NodeCronScheduler`: UTC, a run never overlaps the next) · `turn/` (`TurnCredentialIssuer`, `CoturnCredentialIssuer`: shared-secret HMAC, 1 h) · `clock/clock.ts` (`Clock`, `systemClock`) · `health/` (`HealthProbe`: database `SELECT 1`, signaling handshake, TURN TCP connect)
- `backend/src/core/realtime/`: Socket.IO for SOS voice at `SIGNALING_PATH` (`/api/v1/socket.io`), built by `createSignalingServer` in the container and attached in `server.ts` · `socket-authentication.ts` (token in `handshake.auth.token`; same checks as `requireUser`) · `socket-events.ts` (`handleSocketEvent`: validate, run, reply `{ok, ...}` or `{ok:false, error}`, log 401/403 as `SOCKET <event>`)
- `backend/src/jobs/`: `ScheduledJobs` (start, stop; a failed run is logged at ERROR) · `health-check.job.ts` (AVL-1: every 5 min, one INFO line with each component's status) · `log-retention.job.ts` (daily at 03:00 UTC: security, activity and failed-sync rows older than 90 days)
- `backend/src/core/openapi/`: `ApiOperation` + `documentedStatuses`, response fields, `buildOpenApiDocument` (OpenAPI 3.1), docs router (`/api/v1/docs`, development only) · `src/api-operations.ts`: all 36 operations (API-36 added in F9, D-031), from each module's `<name>.openapi.ts`
- `backend/src/modules/<name>/`: `<name>.routes.ts → .controller.ts → .service.ts` (+ repository, schemas, model, openapi) · modules: `health` (API-01; API-30 component checks, 3 s timeout), `users` (API-02–05, account status, `findProfile`; `PUT /me` never re-creates a deleted account; a push ID leaves any other user it was saved for, D-030), `system-defaults` (read defaults), `contacts` (API-06–09, invites; API-36 `POST /invites/preview`: whose invite a code is, D-031), `journeys` (API-10), `risk-events` (API-11, checks linked journey/incident), `incidents` (API-12–17: incidents, evidence, shares repositories; `UserSafeNotification`; own incident, active incidents with latest location), `emergency-alerts` (API-18–21: one push alert per contact per incident, claimed in one SQL statement per `alertId`; SMS status sync; alert list; emergencies for contacts), `voice` (API-22–23 + `voice.signaling.ts`: one room per incident; join, offer, answer, ice-candidate, leave), `profile-backups` (API-24–26: stores the phone-encrypted backup only while consent has backup on, checked and locked in the same SQL statement), `security-logs` (record, list) · `failed-sync-requests` (API-31 count, B-4 option a) · `admin` (API-27–35: writes the AdminActivityLog row first, then calls the module that owns the data; masked phone from SQL)
- `backend/migrations/NNNN_<name>.sql`: plain SQL, `-- Up Migration` / `-- Down Migration`; never edit a merged one, add a new file
- `backend/src/db/`: `sql.ts` (`sql` tag → parameters) · `query-runner.ts` (`many`/`one`/`execute`, rows parsed with zod; `requireRow`) · `database.ts` (pool, `transaction`) · `migrations.ts` + `migrate.ts` (runner, CLI)
- `backend/tests/`: mirrors `src/`; `support/build-test-app.ts` builds the real app with a `RecordingLogger` and auth fakes (`support/auth/`: `FakeTokenVerifier` with `TestToken`s, `FakeAccountStanding`, `RecordingSecurityEventRecorder`); `*.db.test.ts` (endpoint tests on the real database: `*.api.db.test.ts`) run one file at a time against `TEST_DATABASE_URL` (recreated per run; `support/database/`: `useTestDatabase`, fixtures, SQLSTATE codes) · `support/request-body.ts`: `withField` for invalid-body tests · `support/build-test-services.ts`: production wiring with a `RecordingPushSender`, `RecordingLogger` and fixed-clock TURN issuer (`TEST_TURN`) · `support/recording-sign-in-accounts.ts`, `support/health/fake-health-probe.ts`, `support/recording-failed-sync-recorder.ts`: B11 fakes · `support/openapi/check-documented-responses.ts`: setup file; every JSON answer in the tests must match the API document (MNT-3) · `support/test-signaling.ts`: the real signaling server on a free port with `socket.io-client` test clients (`connect`, `send`, `nextEvent`, `collectEvents`)
- `mobile/lib/`: `main.dart` → `bootstrap.dart` (reads `AppConfig`, starts Firebase from the team's git-ignored `android/app/google-services.json` and `ios/Runner/GoogleService-Info.plist` (D-026; Google services Gradle plugin in `android/settings.gradle.kts`), runs `ProviderScope` with `appConfigProvider` overridden) → `app.dart` (`PingoApp`, `MaterialApp.router`) · `core/config/app_config.dart` (`ConfigKey`, `AppConfig.fromEnvironment`: fails fast, `https` only in release, SEC-4; `appVersion` from Flutter's build name and number) · `core/di/core_providers.dart` · `core/l10n/` (UI-6: `arb/app_en.arb` template + `arb/app_ur.arb`, same messages, each with a description; `AppLocalizations` generated by `flutter pub get` into `generated/`, git-ignored; `context.l10n`; `AppLanguage` en/ur; `languageProvider`: null follows the phone) · `mobile/l10n.yaml` · `core/routing/` (`AppRoute` enum of paths, each with its `AccountStage`; `redirectFor` keeps the user on their stage's screens; `routerProvider` follows `accountProvider`) · Material comes from `package:material_ui` (D-024) · `mobile/analysis_options.yaml` (strict) · `mobile/test/` mirrors `lib/`; `test/core/l10n/no_hardcoded_text_test.dart` fails on any string literal in widget code (`app.dart`, `presentation/`, `core/widgets/`)
- `mobile/lib/core/database/`: `app_database.dart` (drift, the 12 SRS 4.4 device tables from `tables/`, schema version 1, foreign keys on, `deleteExpiredJourneyLocations`; `app_database.g.dart` generated and committed) · `encrypted_database.dart` (`appDatabaseFile`, `openEncryptedDatabase`: SQLCipher raw key, refuses to open without SQLCipher; a file without its key is replaced) · `database_key.dart` (random 32-byte key, `isDatabaseKey`) · `database_key_store.dart` (`DatabaseKeyStore`, `SecureDatabaseKeyStore`: Keystore / Keychain) · `core/domain/enums.dart` (SRS 4.4 enumerations, stored by name) · `core/constants.dart` (`AppConstants`, each with its SRS ID) · `appDatabaseProvider` in `core/di`, opened in `bootstrap.dart`, which then deletes trails older than 30 days · `mobile/build.yaml` (drift: times as ISO text) · `android/app/src/main/res/xml/data_extraction_rules.xml` (no backup or transfer) · tests: `test/support/database_rows.dart` (test rows), `fake_database_key_store.dart`; `NativeDatabase.memory()` for schema tests
- `mobile/lib/core/network/`: `ApiClient.send(ApiRequest)` (`DioApiClient`, `createApiDio`: base URL, timeouts, `IdTokenInterceptor`), `ApiRequest` (method, path, body; stored as JSON in the queue), `ApiFailure` (`ApiError` with the 5.3 `ApiErrorCode`, `ApiUnreachable`), `IdTokenSource` (the `AuthService`, F6) · `core/platform/connectivity_monitor.dart` (`ConnectivityMonitor`, connectivity_plus) · `core/sync/`: `SyncQueue` (`start`, `enqueue`; sends on enqueue, reconnect, timer, start-up; one run at a time), `QueueProcessor` (`processDue`, `sendOutcomeOf`: wait / set aside / done, D-025), `QueuedOperationStore` (one row per record, emergency first, results apply only to the request sent), `retryWait` (A5.8) · `core/time/clock.dart`, `core/logging/app_logger.dart`, `core/ids/id_generator.dart` · providers in `core/di/core_providers.dart` and `sync_providers.dart`; `bootstrap.dart` builds the `ProviderContainer` and starts the queue · tests: `test/support/` `FakeBackend` (records by path), `FakeConnectivityMonitor`, `FakeTimers`, `FakeClock`, `RecordingLogger`, `queued_requests.dart`
- `mobile/lib/core/theme/` (D-027): `app_colors.dart` (`AppColors`), `app_text_styles.dart` (`AppTextStyles`, the phone's font), `app_dimensions.dart` (`AppSpacing`, `AppRadii`, `AppSizes`: heights are minimums, touch targets 48; `AppMotion`), `app_theme.dart` (`buildAppTheme()`) · `core/widgets/`: `AppButton` (primary, outline, emergency, safe; regular or small), `AppTextField`, `StatusChip` (`StatusTone`), `AppHeader`, `AppNavigationBar` (`AppTab`), `AppCard` / `AppListCard` / `AppListRow` / `RowChevron`, `AppSwitch`, `AppRadio`, `IconTile`, `InitialsAvatar`, `NoteBanner`, `OfflineBanner`, `AppDialog` + `showAppDialog`, `directionalIcon` (flips in RTL), `ScreenBody` (content with the buttons at the bottom; they scroll together), `ScreenHeading`, `PromptLink`, `EmphasisText`, `InlineError` · `core/formatting/initials.dart` · icons: `TablerIcons` (flutter_tabler_icons) · `lib/dev/`: widget gallery at `/dev/widgets`, registered only when `kDebugMode`; samples in `gallery_samples.dart` (English, not translated) · tests: `test/support/themed_app.dart` (`pumpThemed`: theme, language, text size; `materialColorOf`), `widget_code.dart` (scans widget code: no text literals, no colours or font sizes)
- `mobile/lib/features/account/` (F6, D-028): `domain/` (`AccountStage`, `AccountFailure`, `AuthService` + `AuthUser`, `AccountService`: the sign-up, verify, sign-in and profile rules, `currentStage()` offline; `account_fields.dart`: field checks, `e164PhoneNumberOf`; `AccountBackend`, `LocalAccount`) · `data/` (`FirebaseAuthService` + `accountFailureOf`, `AccountApi`: API-02/03, `AccountStore`: Users + Consent rows) · `presentation/` (`AccountController` / `accountProvider`: the stage, `restore()` in `bootstrap.dart`; `AccountRequest` mixin: one request at a time, failure under the form; `account_messages.dart`; SCR-01–06 screens) · `auth_providers.dart`, `account_providers.dart` · `core/platform/device_details.dart` (`DeviceDetails`, `deviceDetailsProvider`) · `core/network/api_paths.dart` (`ApiPath`)
- `mobile/test/` account support: `support/fake_auth_service.dart` (`FakeAuthService`: accounts by email, `openVerificationLink`, `restoreSignIn`, `failNextRequest`), `fake_account_backend.dart` (`FakeAccountBackend`, `testDevice`, `testPreferences`), `account_harness.dart` (`AccountHarness`: the real `AccountService` over the fakes and an in-memory database; `overrides`), `account_app.dart` (`AccountApp`: drives `PingoApp` by on-screen texts; `visitEveryScreen`), `account_stage.dart` (`accountAt(stage)`)
- `mobile/lib/core/platform/` (F7, D-029): `phone_access.dart` (`RequiredAccess`: the seven SCR-07 items in order, `isSetting`; `AccessStatus`; `PhoneAccess`) · `plugin_phone_access.dart` (`PluginPhoneAccess` over permission_handler; SMS, battery and "Pause app activity" are Android only; `unusedAppSettingChannel` → `android/.../UnusedAppSettingChannel.kt`, registered in `MainActivity`) · `app_foreground.dart` (`AppForeground.resumed`) · providers `phoneAccessProvider`, `appForegroundProvider` in `core/di/core_providers.dart`
- `mobile/lib/features/onboarding/` (F7): `domain/` (`AccessCheck`: statuses, `missing`, `allDone`, `isBlocked`; `OnboardingService`: check, allow (a refused item opens phone settings next), confirm (queues API-05, then marks this phone), `safetyActivityChanges`; `LocalOnboarding`, `ConsentBackend`) · `data/` (`OnboardingStore`: Consent row of this phone, active emergency or journey, drift table updates; `ConsentSync`: `PUT /me/consent` through the queue) · `presentation/` (`AccessController` / `accessProvider`: checks on sign-in, return to the app and emergency or journey changes; `refresh()` in `bootstrap.dart`; SCR-07 `BeforeYouStartScreen` with `AccessRow`, SCR-08 `AppBlockedScreen`; `access_texts.dart`) · `core/routing/app_stage.dart` (`AppStage`: account stage + access; `checking` keeps the user where they are) · `core/widgets/status_mark.dart`
- `mobile/test/support/` onboarding: `fake_phone_access.dart` (`FakePhoneAccess`: statuses, `answers`, `requested`, `settingsOpened`, `notOnThisPhone`), `fake_app_foreground.dart`, `recording_consent_backend.dart`; `AccountHarness` wires them in (`phone`, `foreground`, `consent`, `confirmOnboardingHere`), `AccountApp.resume()` / `tapAccessButton`, `accessAt(check)` / `accessCheck(...)` in `account_stage.dart`
- `mobile/lib/features/push/` (F8, D-030): `domain/` (`ReceivedPush` + `PushEvent`; `PushNotifier` + `PushNoticeTexts`: one notification per incident, `notificationIdFor` in `local_notifications.dart`; `PushRegistration`) · `presentation/` (`PushController` / `pushProvider`: registers at start-up and sign-in, sends each push ID while signed in, unregisters on sign-out, shows pushes while on screen; `start()` in `bootstrap.dart`; `LocalizedPushNoticeTexts`) · `background_push.dart` (`showBackgroundPush`, registered in `bootstrap.dart`) · `push_providers.dart` · `core/platform/push_messaging.dart` (`PushMessaging`, `FirebasePushMessaging`: installation ID through `register()` / `onRegistered`; `pushDataOf`) and `local_notifications.dart` (`LocalNotifications`, `PluginLocalNotifications`, `NotificationChannel`) · account: `domain/device_registration.dart`, `data/device_registration_sync.dart` (`PUT /me` with the push ID through the queue, `profileOperationId`), `profileRequest()` in `account_api.dart` · Android `res/drawable/ic_notification.xml`, `res/raw/keep.xml`, desugaring in `build.gradle.kts`; the installation-ID flag in `AndroidManifest.xml` and `Info.plist` (Firebase refuses `register()` without it; a test checks both)
- `mobile/test/support/` push: `fake_push_messaging.dart` (`FakePushMessaging`: `renew`, `receive`, call counts), `recording_notifications.dart`, `recording_device_registration.dart` (`failNext`); `aUser()` in `database_rows.dart`
- `mobile/lib/core/platform/` (F9, D-031): `sms_sender.dart` (`SmsSender`, `SmsOutcome` sent / failed / cancelled; `PlatformSmsSender` over the `com.fyp.safetysystem/sms` channel → `android/.../SmsChannel.kt`: `SmsManager`, parts, one-time app-only receiver; `ios/Runner/SmsChannel.swift`: pre-filled composer; both registered at start-up, a test checks the wiring and the Xcode project) · `phone_contacts.dart` (`PhoneContacts`, `PluginPhoneContacts`: one entry per number, flutter_contacts) · `core/formatting/phone_number.dart` (`readablePhoneNumber`) · providers `smsSenderProvider`, `phoneContactsProvider`
- `mobile/lib/features/contacts/` (F9): `domain/` (`TrustedContact`, `ContactOwner`, `InviteOutcome`; `ContactFailure`; `contact_fields.dart`: `internationalNumberOf` (own country), `contactNameOf`, `inviteCodeOf`, `matchesSearch`; `contacts_sources.dart`: `LocalContacts`, `ContactsBackend`, `ContactsSync`, `InvitationsBackend`, `InviteTexts`; `ContactsService`: add, resend, switches, remove, `refresh()`; `InvitationService`: preview, accept) · `data/` (`ContactsStore`: TrustedContacts rows of the user; `ContactsApi`: API-06/07 direct, API-09/36; `QueuedContactsSync`: `contact:<id>` through the queue) · `presentation/` (`ContactsController` / `contactsProvider`; SCR-16 `TrustedContactsScreen` with `ContactRow`, SCR-17 `AddContactScreen`, SCR-18 `ContactDetailsScreen`, SCR-19 `InvitationsScreen`; `contact_messages.dart`; `LocalizedInviteTexts`: the SMS in the user's language) · `contacts_providers.dart` · routes `AppRoute.trustedContacts`, `addContact`, `contactDetails` (`?id=`), `invitations` · `SyncQueue.isQueued`, `ApiRequest.post`
- `mobile/test/support/` contacts: `contacts_harness.dart` (`ContactsHarness`: the real `ContactsService` over the fakes on an `AccountHarness`; `keep`, `kept`, `overrides`), `fake_contacts_backend.dart` (`contactAccepts`, `inviteCodeOf`, `unreachable`, `failNext`), `recording_contacts_sync.dart`, `fake_sms_sender.dart`, `fake_phone_contacts.dart`; `AccountApp(overrides:)`, `openTab(tab)`, `tap`
- `mobile/lib/features/home/` (F10, D-032): `domain/` (`DayPart.at`: hours in `AppConstants`; `Greeting`; `HomeService.greeting()` over `LocalProfile`) · `data/profile_store.dart` (name from the Users row) · `home_providers.dart` (`greetingProvider`) · `presentation/` (SCR-09 `HomeScreen`, `SosButton`: hold 2 s with a filling ring, E1, `JourneyCard` (`TODO(J5)`), `EmptyTabScreen` for tabs not built yet, `MainShell`: the bottom navigation; back on another tab goes Home) · `core/routing/app_router.dart`: the five tab routes in one `ShellRoute` (`NoTransitionPage`), opened screens on top · `AppTabRoute` (`tab.route`, `AppTabRoute.at(path)`) in `app_route.dart` · `core/widgets/connection_chip.dart` (`ConnectionChip`: Online, Offline, Unknown) over `connectionProvider` in `core/di/sync_providers.dart` · tests: `AccountHarness.connectivity` (online at start; `fail()` for Unknown)
- `mobile/lib/features/emergency/` (E1, D-033): `domain/` (`Incident`, `LocationEvidence`; `EmergencyState`: `NoEmergency`, `EmergencyActive` (`savedOnPhone`), `SafetyCheckPending` (E3); `emergency_sources.dart`: `LocalIncidents`, `IncidentSync`, `EmergencyCommunicator` (M4 hand-over: `AlertOrchestrator`, C1); `EmergencyService`: `current`, `start` (save, queue, then the state), `followUp` (alerts + start location, 10 s; failures logged)) · `data/` (`IncidentStore`: Incidents and location Evidence rows; `QueuedIncidentSync`: API-12/13 as `incident:<id>` / `evidence:<id>`, emergency priority) · `presentation/` (`EmergencyController` / `emergencyProvider`: `restore()` in `bootstrap.dart`, `activateSos()`; SCR-13 `EmergencyActiveScreen`) · `emergency_providers.dart` · `AppStage.emergency` comes first once signed in → `AppRoute.emergencyActive` · `core/platform/location_source.dart` (`LocationSource`, `LocationFix`, `GeolocatorLocationSource`: null when the phone gives none) · `core/formatting/clock_time.dart` (`clockTimeOf`) · tests: `test/support/` `fake_location_source.dart`, `recording_incident_sync.dart`, `recording_communicator.dart`, `counting_ids.dart`; `AccountHarness.emergency` (the real service over the fakes), `emergencyAt(state)` in `account_stage.dart`
- `mobile/lib/features/emergency/` (E2, D-035): `domain/` (`EmergencyOverview` + `ContactAlert`; `EmergencyService.end` (`endedAt` once; save, then queue API-12), `watchOverview`, `followUpEnd` (C4: the alerts stop first); `SafeNotice`: online nothing (the backend pushes), offline or unknown one SMS per SOS recipient in the user's language; `LocalSafeAudience`, `SafeTexts` in `emergency_sources.dart`) · `data/` (`sosRecipientsOf`: active with SOS sharing on, in the order added; `IncidentStore.end` (only where `endedAt` is empty), `watchOverview` (read again on each write to contacts, alerts or evidence); `SafeAudienceStore`) · `presentation/` (`EmergencyController.endEmergency` (one at a time), `emergencyOverviewProvider`; SCR-13 with `EmergencyLocationCard` (`TODO(J1)` map) and `EmergencyAlertsCard`, `TODO(V2)`/`TODO(I2)` for Hold to talk and Add details; SCR-15 `EndEmergencyDialog`; `LocalizedSafeTexts`) · `core/formatting/name_list.dart` (`nameListOf`) · `AppHeader(emergencyDot:)` · `StatusChip`: the word wraps; `AppDialog`: scrolls · tests: `AccountHarness.sms`, `FakeConnectivityMonitor.failReads()`, more options on `aContact` and `anAlert` in `database_rows.dart`
- `mobile/lib/features/emergency/` (E3, D-036): `domain/` (`SafetyCheck`: a RiskEvent, `closedAs`; `SafetyCheckPending` (check + deadline); `safety_check_sources.dart`: `LocalSafetyChecks`, `SafetyCheckSync`, `SafetyCheckNotice`; `SafetyCheckService`: `current`, `start` (keep, queue, notify), `timeLeft`, `confirmSafe`, `requestHelp` / `expire` (emergency first with trigger `safety_check`, then the check closed with its incident); `isolated_step.dart`: `runIsolated`, shared with `EmergencyService`) · `data/` (`SafetyCheckStore`: RiskEvents rows, the response time from the Users row; `QueuedSafetyCheckSync`: API-11 as `riskEvent:<id>`, normal priority, after the incident) · `presentation/` (`EmergencyController.startSafetyCheck` (journey monitoring and risk detection call it), `confirmSafe`, `requestHelp`, the deadline timer from `timerStarterProvider`; an SOS while a check starts or waits answers it with help; SCR-12 `SafetyCheckScreen` (countdown ring); `SafetyCheckNotification` on the "Safety checks" channel (`TODO(P2)` language); `safetyCheckReasonOf`) · `AppStage.safetyCheck` → `AppRoute.safetyCheck` · `core/time/timer_starter.dart` (`TimerStarter`, also used by `SyncQueue`) · `LocalNotifications.cancel`, `NotificationChannel.safetyChecks` · `core/formatting/countdown.dart` (`countdownOf`) · debug trigger `lib/dev/presentation/dev_safety_check_screen.dart` at `/dev/safety-check` (`--route /dev/safety-check`; starts a `risk_threshold` check 10 s later, `DevSafetyCheck`) · tests: `AccountHarness.safetyChecks` (+ `safetyCheckSync`, `notifications`), `recording_safety_check_sync.dart`; controller tests override `timerStarterProvider` with `FakeTimers`; `aUser(safetyCheckTimeoutSeconds:)`
- `mobile/lib/features/emergency/` (E4, D-037): `domain/` (`PowerButtonSosService` with a `PressPattern` (E5): A5.9, 3 presses within 3 s; it holds the switch, the presses and the logs) · `presentation/` (`PowerButtonSosController` / `powerButtonSosProvider`: `start()` in `bootstrap.dart`, `turnOn`/`turnOff` for SCR-27, off at sign-out, the pattern calls `EmergencyController.activateHardwareSos()` (trigger `hardware`) when signed in and onboarded, also while blocked; `powerButtonNoticeProvider`: the notification texts in the app's language) · `core/platform/power_button.dart` (`PowerButton`, `PlatformPowerButton`: `isAvailable` Android only; channels `com.fyp.safetysystem/power_button` and `…/presses`) → `android/.../PowerButtonChannel.kt` (screen on/off as presses), `PowerButtonService.kt` (foreground service, `specialUse`), `PowerButtonNotification.kt`, `PowerButtonSettings.kt` (the switch, phone only, off by default), `BootReceiver.kt` (after a restart or update; also restarts C5's `LocationService`) · `AppEngine.kt`: the one Flutter engine of the process, with the app's channels; `MainActivity` shows it and leaves it running · `lib/features/settings/presentation/` (SCR-26 `SettingsScreen`: the Safety settings row; SCR-27 `SafetySettingsScreen`: the power-button switch; the rest is `TODO(P2)`) · route `AppRoute.safetySettings` · tests: `test/support/fake_power_button.dart` (`FakePowerButton`: `press`, `failNext`, `holdAnswer`), `AccountHarness.powerButton`; `AccountApp.restore()` starts power-button SOS like `bootstrap.dart`
- `mobile/lib/features/emergency/` (E5, D-038): `domain/press_pattern.dart` (`PressPattern`: n presses within a window; power-button SOS and discreet SOS) · `EmergencyActive.quiet` + `shown()`; `EmergencyService.start` makes a `discreet` start quiet · `EmergencyController.discreetTap()` (3 taps within 1.5 s, `AppConstants.discreetSosTaps`/`discreetSosWindow`, time from `clockProvider`); a quiet emergency shows on `AppForeground.shown` and after an SOS of another kind · `AppStage.of`: only a shown emergency goes to SCR-13 · Home: `GestureDetector` around the greeting (`excludeFromSemantics`) · `core/platform/app_foreground.dart`: `shown` (back into view after hidden, paused or detached; `resumed` unchanged) · tests: `FakeAppForeground.resume()` (back from elsewhere: resumed and shown) and `resumeAfterDialog()`; controller and Home tests override `clockProvider` with `harness.clock`
- `mobile/lib/features/alerts/` (C1, D-039): `domain/` (`EmergencyAlert` + `SmsFailureReason`; `alert_sources.dart`: `AlertRecipient`, `LocalAlerts`, `PushAlertChannel` + `PushAlertResult`, `SmsAlertChannel`; `AlertOrchestrator`: the `EmergencyCommunicator`: one push request online; an SMS, one at a time and only when the phone can send one, to the contacts the push didn't reach, or to all offline; otherwise they wait as pending for C4; each contact's alert kept) · `data/alert_store.dart` (`AlertStore`: the incident's user's SOS contacts; one row per contact and incident, a new alert replaces it, ID included) · `alerts_providers.dart` (`alertOrchestratorProvider`; `pushAlertChannelProvider` (C2) and `smsAlertChannelProvider` (C3)) · `emergencyCommunicatorProvider` → the orchestrator · shared: `core/database/sos_recipients.dart` (`sosRecipientsOf`), `core/logging/run_isolated.dart` (`runIsolated`), `ConnectivityMonitor.isConnectedOrAssumeOffline(logger)` (unreadable counts as offline) · tests: `test/support/fake_alert_channels.dart` (`FakePushAlertChannel`, `FakeSmsAlertChannel`, `pushedTo`), `recording_local_alerts.dart` (`kept`)
- `mobile/lib/features/alerts/` (C2, D-040): `data/push_alert_api.dart` (`PushAlertApi`: the `PushAlertChannel`; API-12 with `incidentRequest` from `queued_incident_sync.dart`, then API-18 with the attempt ID and the latest location, `AlertStore.latestLocationOf`) · `data/emergencies_api.dart` (`EmergenciesApi`: API-21) · `domain/received_emergency.dart` (`ReceivedEmergency`, `ReceivedEmergencies`; `ReceivedEmergencyView`: loading, ongoing (`current`), over, unreachable; `ReceivedEmergencyReader.refresh(incidentId, shown:)`) · `presentation/` (`ReceivedEmergencyController` / `receivedEmergencyProvider(incidentId)`: every 15 s while open, `AppConstants.receivedEmergencyRefresh`, and on a push about it; `AlertOpener` / `alertOpenerProvider`: notification taps, the launch tap (`start()` in `bootstrap.dart`) and an on-screen alert push open SCR-20 at `AppStage.ready`; SCR-20 `EmergencyAlertScreen` with `TODO(J1)`/`TODO(V3)`/`TODO(V2)`) · route `AppRoute.emergencyAlert` (`emergencyAlertOf(id)`, `?incident=`) · `LocalNotifications.taps` / `launchTap()`, `AppNotification.payload` (the push notifications carry the incident ID) · `core/formatting/coordinates.dart` (`coordinatesOf`) · `AppTextStyles.cardValue` · tests: `test/support/received_alerts.dart` (`ReceivedAlerts`, `openAsContact`, `ownerEmergency`, `ownerPush`), `fake_received_emergencies.dart`, `AccountApp.startAlertOpener()`
- `mobile/lib/features/alerts/` (C3, D-041): `domain/alert_sms.dart` (`AlertSms`: the `SmsAlertChannel`; the text from `AlertTexts` in the profile's language with the incident's newest kept location, else the phone's last known, never waiting; `isAvailable` = `SmsSender.canSend`) · `alert_sources.dart`: `AlertSender`, `LocalAlerts.senderOf`, `AlertTexts`, `AlertSync` · `data/queued_alert_sync.dart` (`QueuedAlertSync`: API-19 as `alert:<id>`, emergency priority, after the incident; `alertOperationId`) · `presentation/localized_alert_texts.dart` (`LocalizedAlertTexts`: `emergencySms` / `emergencySmsNoLocation`; the Urdu SMS texts carry Unicode direction marks around the name, time and coordinates) · `SmsSender.canSend` (Kotlin: SMS permission, SMS feature, SIM ready, operator) · `LocationSource.lastKnown` · `core/formatting/coordinates.dart` `mapLinkOf` (`AppConstants.mapLinkPrefix`) · `ApiPath.emergencyAlert` · `bootstrap.dart` loads the date formats of every language (`initializeDateFormatting`) · tests: `test/support/recording_alert_sync.dart`, `FakeSmsSender.available` / `availabilityFailure`, `FakeLocationSource.lastKnownFix`, `RecordingLocalAlerts.sender`; tests that write an SMS with a time call `setUpAll(initializeDateFormatting)`
- `mobile/lib/features/alerts/` (C4, D-042): `AlertOrchestrator.retry` (the selected contacts not reached yet, by C1's rules; rounds one at a time; a failed round logged, counts as waiting) and `emergencyEnded` (stops the rounds, then `retrying` → `failed`); a failed attempt is `retrying` · `LocalAlerts.alertsOf` · `PushAlertChannel.send(reachedBySms:)`: API-19 for the SMS that reached their contacts, then API-18 (`smsAlertRequest`, shared with `QueuedAlertSync`) · `presentation/alert_retry_controller.dart` (`AlertRetryController` / `alertRetryProvider`: follows the emergency; 5 s, doubling to 5 min with `retryWait`, at once on reconnection; its state shows the SCR-13 note `emergencyAlertsWaiting`; read in `bootstrap.dart`) · `EmergencyCommunicator.emergencyEnded`, `EmergencyService.followUpEnd` (replaces `tellContactsSafe`) · `ConnectivityMonitor.readableChanges(logger)` · backend: API-18 pushes to no contact a synced SMS reached (`startPushAttempt`), `listContactAlerts` · tests: `AccountHarness.alerts` (the real orchestrator over `pushAlerts`, `smsAlerts`, `alertSync`; a test may replace it), `RecordingCommunicator.ended` / `holdEnd` / `endFailure`, `RecordingLocalAlerts.failReads`, `PushAttempt.reachedBySms`
- `mobile/lib/features/emergency/` (C5, D-043): `EmergencyService.recordLocation` (one reading: the location now, 10 s, `AppConstants.emergencyLocationTimeLimit`; else the phone's last known if newer than any kept, with its time, and "unavailable" once until one is found; kept and queued only while the emergency hasn't ended) · `domain/emergency_location_sharing.dart` (`EmergencyLocationSharing`: follows the emergency; a reading every 15 s, `emergencyLocationInterval`, one at a time; starts and stops background location) · `presentation/emergency_location_sharing_provider.dart` (`emergencyLocationSharingProvider`, read in `bootstrap.dart` after the restore), `background_location_notice.dart` (the neutral notice, FR-3) · `IncidentStore.saveLocation` (in one transaction with the check that the emergency goes on; returns whether kept), `latestLocation`, `latestKnownLocation` · `core/platform/background_location.dart` (`BackgroundLocation`, `PlatformBackgroundLocation`, Android only; channel `com.fyp.safetysystem/background_location`) → `android/.../BackgroundLocationChannel.kt`, `LocationService.kt` (foreground service, type `location`, `canStart`), `LocationSettings.kt` · `core/platform/ongoing_notice.dart` + `OngoingNotice.kt` (the notification texts of both services; `PowerButtonNotice` before) · `core/l10n/app_texts.dart` (`appTextsProvider`: texts without a screen) · tests: `test/support/fake_background_location.dart` (`FakeBackgroundLocation`: `running`, `notices`, `stops`, `failNext`, `isAvailable`), `AccountHarness.backgroundLocation`
- `mobile/lib/features/journey/` (J1, D-044): `domain/` (`Destination`; `PlaceSearch` + `PlaceSearchFailure`: `PlaceSearchUnreachable`, `PlaceSearchUnavailable`; `DestinationSearch`: 3 letters at least, near the last known location, a refusal logged) · `data/mapbox_place_search.dart` (`MapboxPlaceSearch`: the Search Box forward search with its own `dio`, never the ID token) · `journey_providers.dart` (`placeSearchProvider`, `destinationSearchProvider`) · `presentation/` (`StartJourneyController` / `startJourneyProvider`: the user's location, the search after a 400 ms pause or on the search key, an older answer dropped, choose, clear; SCR-10 `StartJourneyScreen` on the Journey tab, `TODO(J2)`) · `core/platform/map_view.dart` (`MapScene`, `MapMarker`, `MapMarkerKind`, `MapViewBuilder`), `map_camera.dart` (`MapCamera.framing`: Web Mercator), `mapbox_map_view.dart` (`MapboxMapView`: light style, no gestures, the markers, the camera set once the map exists) · `mapViewProvider` in `core/di/core_providers.dart` · `core/widgets/app_map.dart` (`AppMap`: rounded, labelled; on SCR-10, SCR-13 and SCR-20) · `AppTextField.onClear` (clear button) · `appLanguageProvider` in `core/l10n/app_texts.dart` · `AppConfig.mapboxAccessToken` (`pk.` only) given to Mapbox in `bootstrap.dart` · tests: `test/support/fake_map.dart` (`FakeMap`, `fakeMapOverride` in `AccountHarness.overrides`, `shownMap`), `fake_place_search.dart` (`holdAnswer`)
- `mobile/lib/features/journey/` (J2, D-045): `domain/` (`PlannedRoute`: the `polyline6` text, metres, travel time, `path`; `RouteSource` + `RouteFailure`: `RouteUnreachable`, `RouteUnavailable`, `RouteNotFound`; `Journey`; `LocalJourneys`; `JourneyService`: `routeTo` (a refusal logged), `start` (one journey at a time; arrival = start + travel time, UTC)) · `data/` (`MapboxDirections`: driving, `polyline6`, full path, 422 = no route; `JourneyStore`: Journeys rows; `mapbox_dio.dart`: `createMapboxDio`, shared with the place search) · `journey_providers.dart` (`routeSourceProvider`, `journeyServiceProvider`) · `presentation/` (`StartJourneyController`: `RouteStatus`, the route once a place is chosen, `startMonitoring()` asks again; SCR-10 route card, notes, Start monitoring → Home, `TODO(J5)`) · `core/geo/` (`GeoPoint`, `decodePolyline6`) · `MapScene.route` (a line under the markers in `MapboxMapView`, `AppSizes.mapRouteWidth`; `MapCamera.framing` takes points) · `core/formatting/route_lengths.dart` (`distanceOf`, `travelTimeOf`) · tests: `test/support/fake_route_source.dart` (`FakeRouteSource`, `testRoute`), `fake_http_adapter.dart` (`FakeHttpAdapter`, `jsonAnswer`, `noConnection`)
- `mobile/lib/features/journey/` (J3, D-046): `domain/` (`JourneyPoint`; `JourneyTracking`: a reading at the start, then every 15 s, `AppConstants.journeyLocationInterval`, one at a time; `JourneyService.recordLocation` (the location now, 10 s, `journeyLocationTimeLimit`; skipped when none or not valid, `LocationFix.isValid`; kept only while the journey is active), `activeJourneyId`, `activeJourneyIds` (read again on each write to the journeys)) · `data/journey_store.dart` (`activeId`, `changes`, `saveLocation`: JourneyLocations rows, in one transaction with the check that the journey goes on) · `presentation/` (`ActiveJourneyController` / `activeJourneyProvider`: `restore()` in `bootstrap.dart`; `journeyTrackingProvider`, read in `bootstrap.dart`) · `core/platform/background_location_keeper.dart` (`BackgroundLocationKeeper`, `BackgroundLocationNeed`: C5's `LocationService` on while an emergency or a journey needs it; `EmergencyLocationSharing` goes through it) + `core/di/background_location_providers.dart` · `core/l10n/background_location_notice.dart` (moved from emergency) · debug screen `lib/dev/presentation/dev_journey_screen.dart` at `/dev/journey` (`--route /dev/journey`, only when Dart starts with the screen; `DevJourneyTrail`: points, largest gap, gaps over 30 s) · tests: `AccountHarness.routes` (`FakeRouteSource`; the journeys are the real ones)
- `mobile/lib/features/journey/` (J4, D-047): `domain/` (`JourneyMonitor`: goes on after a restart from the checks the journey already started and the places since (`MonitoredJourney.recentPlaces`, `deviationAsked`, `delayAsked`); after each reading, deviation (beyond the user's threshold 3 readings in a row, `AppConstants.deviationConfirmationReadings`; once per time off the route), arrival time (the rest of the route at the planned pace) and delay (beyond the user's threshold; once per journey, never at the destination); `MonitoredJourney`, `JourneyProgress`; `JourneyService.monitorOf`, `recordLocation` returns the place kept, `start` queues the summary; `JourneyTracking`: evaluates each reading (the monitoring read before the reading is kept), `SafetyCheckStarter` → `EmergencyController.startSafetyCheck`, the progress shown; `JourneySync`) · `data/` (`JourneyStore.monitored`: route, times, the user's thresholds, the newest places, the journey's RiskEvents; `QueuedJourneySync`: API-10 as `journey:<id>`, normal priority, at the start so it reaches the backend before its safety checks) · `presentation/journey_progress_controller.dart` (`journeyProgressProvider`, for SCR-11 in J5) · `journeySyncProvider` · `core/geo/route_line.dart` (`RouteLine`, `RoutePosition`: distance to the route and along it, flat map per stretch) · `ApiPath.journey` · `/dev/journey` also shows the progress (`DevJourneyProgress`) · tests: `test/support/journey_traces.dart` (recorded GPS traces: `onRouteTrace`, `offRouteTrace`, `gpsJumpTrace`), `polyline_encoding.dart` (`encodePolyline6`), `testRoutePath` (Islamabad) in `fake_route_source.dart`, `recording_journey_sync.dart`, `AccountHarness.journeySync`
- `mobile/lib/features/journey/` (J5, D-048): `domain/` (`JourneySummary`: what API-10 gets, `status` from `endedAt`; `Journey.summary`; `JourneyOverview`: SCR-11's where to, path and planned arrival; `JourneyService.end` (kept once, then the ended summary queued; false when it can't be kept) and `overviewOf`; `JourneyProgress.place`: the last place kept; `JourneyTracking` shows the known progress as soon as the journey is read) · `data/` (`JourneyStore.end` (one transaction), `overview`; `QueuedJourneySync.putJourney(JourneySummary)`: the end replaces an unsent start in its place, or goes after the checks) · `presentation/` (`JourneyTabScreen`: SCR-11 while a journey goes on, else SCR-10; SCR-11 `ActiveJourneyScreen` (map, built in its first frame so Mapbox never hands it the channel of SCR-10's closing map; `_JourneyCard`, offline strip, location-off note with Open phone settings, End journey → `EndJourneyDialog` → Home, small SOS); `ActiveJourneyController.endJourney`; `journeyOverviewProvider`; `RouteFigure` shared with SCR-10) · Home `JourneyCard(active:, destinationName:)`: View journey · `SosButton(size: SosButtonSize.small)` · `AccessCheck.isOff` · `redirectFor(journeyGoingOn:)`: "I'm safe" on a check returns to the Journey tab while a journey goes on · tests: `active_journey_screen_test.dart`, `journey_offline_sync_test.dart` (the real queue, store and service with `FakeBackend`: J5's done-when)
- `mobile/integration_test/` (J6, D-049): `journey_flow_test.dart` (on a phone, in real time, over an SQLCipher file and the harness's fakes: SCR-10 → Start monitoring → a `route_deviation` check at the third reading beyond 100 m → no answer → the emergency 60 s later, with PER-2 and PER-3 timed; then 20 SOS holds for PER-1 and USE-2; the figures go to `binding.reportData`) · `support/simulated_drive.dart` (`SimulatedDrive`: a recorded trace replayed at one reading per interval from `start()`, DEP-7) · `mobile/test_driver/integration_test.dart` (`integrationDriver()`) · `AccountHarness(database:, clock:, location:)`: `serviceClock`, `phoneLocation` · results in `docs/test-results/` (`J6-journey-performance.md` + the raw JSON)

---

## 9. Progress

**Overall: 60 %** · **Checkpoint target: 60 %**

**▶ NEXT STEP: CHECKPOINT 60 %, then I1 · Incident list and details.** The team runs the checkpoint demo script (`docs/DEVELOPMENT_PLAN.md`, "CHECKPOINT · 60 %") on two real Android phones with SIM cards, against the real backend and Firebase, together with the real-phone checks below. Then tag `v0.6.0-checkpoint`, record the demo in `docs/test-results/checkpoint.md` and update the README status. I1 doesn't depend on the demo and can start meanwhile.

**Still to do on real phones (team, two Android phones with SIM cards):**
- F8 (D-030): signed in as a contact, a push from the backend shows in the foreground, in the background and after the app is closed, and "is safe" replaces "needs help"; also sign out (once P2 adds the button) and confirm alerts stop.
- F9 (D-031): user A invites B by SMS, the SMS really arrives on B's phone, B accepts with the code, and A sees B as Active. (On the emulators the SMS left A but had to be delivered to B through the emulator console.)
- C3 (D-041): with mobile data and Wi-Fi off, the owner holds SOS, the contact's phone receives the alert SMS (also in Urdu), and its link opens the right spot in Google Maps; in airplane mode the alert waits as pending. On the emulators the SMS was delivered to the second one through the emulator console.
- C2 (D-040): the owner holds SOS, and the contact's phone shows "needs help" with the app in the background, closed (swiped away and after a restart) and open; the tap opens "Emergency alert received" with the location, which updates while it is open; "I'm safe" shows it ended.
- C5 (D-043): with the owner's phone locked in a pocket or the app swiped away, the contact's "Emergency alert received" follows the owner as they move (a new location every 15 s); indoors without GPS, it keeps the last location with its time; "I'm safe" stops it, and the "PINGO is running" notification goes away.
- J3 (D-046): a 15-minute real drive with the phone locked in a pocket: open `/dev/journey` afterwards (a debug build started with `--route /dev/journey`) and check that no gap is over 30 s; the "PINGO is running" notification shows during the journey; after restarting the phone during the journey, points go on without opening the app (on the emulator the first boot after a shutdown was too overloaded to record until the app was opened; a normal reboot recorded); and a safety check started during the journey (`/dev/safety-check`) escalates on time with another app in front.
- J4 (D-047): on a real drive, leave the route on purpose for about a minute (e.g. a parallel street more than 100 m away): one "You've left your planned route" safety check comes at the third reading off the route, none while staying off it, and none for a short GPS jump; a stop of more than the delay threshold (set it to 5 min in the backend preferences until P2) asks once that the journey is taking longer; after restarting the phone during the journey, neither is asked again.
- J6 (D-049): run the integration test on a real Android phone (`flutter drive ... -d <phone>`, see §8) and add its figures to `docs/test-results/J6-journey-performance.md` beside the emulator's.
- J5 (D-048): on a real drive, end the journey in airplane mode after a safety check answered "I'm safe": the summary (`ended`) and the check reach the backend within seconds of turning airplane mode off, and the "PINGO is running" notification goes away at the end; during a journey, turning off location for PINGO in the phone's settings shows the note on Active journey, and the app is blocked once the journey ends.
- E4 (D-037): with a screen lock set and the phone locked, power-button SOS turned on: 3 presses within 3 s start the emergency (trigger `hardware`) with the app closed, also after a restart; 2 presses, or the switch off, start nothing.

**Paused: iOS (resume when told)** (D-034; Android only until the user says to resume iOS):
- F1/F10 (D-026): the first iOS build on Codemagic. It needs the team's Codemagic account, with the team's `GoogleService-Info.plist` given to Codemagic. It compiles `SmsChannel.swift` (F9) for the first time.
- F8 (D-030): iOS push. It needs the Apple Developer Program and an APNs key uploaded to Firebase; then check a push on an iPhone in all three app states.
- F9 (D-031): check the SMS invite on an iPhone (the pre-filled composer from `SmsChannel.swift`).
- C3 (D-041): the alert SMS through the iOS composer, and `canSend` in `SmsChannel.swift` (Swift side; until then iOS logs it and tries the SMS).
- C4 (D-042): on iOS each SMS retry would open the composer again; decide how often to ask.
- C5 (D-043): the emergency's location with the app in the background on iOS ("Always" location and the location background mode); until then iOS shares it while the app runs.
- J6, V4: the iOS build check on Codemagic.
- D4: the iOS release build through Codemagic and TestFlight.

### Phase 0 · Setup (2 %)
- [x] S1 Repository and tooling: https://github.com/0xMudasir/safety-system (private); CI passed on test PR #1
- [x] S2 Development infrastructure (Docker: PostgreSQL 18 + coturn)
- [x] S3 Team confirms DECISIONS Section A (D-009)

### Phase 1 · Backend (30 % → 32 %)
- [x] B1 Backend scaffold, health endpoint (API-01)
- [x] B2 Database schema and migrations
- [x] B3 Auth, authorization, security logging
- [x] B4 Users, preferences, consent (API-02–05)
- [x] B5 Trusted contacts and invites (API-06–09)
- [x] B6 Journey and risk event sync (API-10–11)
- [x] B7 Incidents, evidence, sharing (API-12–17)
- [x] B8 Emergency alerts (API-18–21)
- [x] B9 Voice: TURN credentials, sessions, Socket.IO signaling (API-22–23)
- [x] B10 Learned-profile backup (API-24–26)
- [x] B11 Admin API (API-27–35) *(B-4: option a, D-020)*
- [x] B12 Jobs, OpenAPI docs, security review → **backend complete** *(tag `v0.3.0-backend` once merged)*

### Phase 2 · Mobile foundation (10 % → 42 %)
- [x] F1 Flutter setup, Android + iOS *(first iOS build paused, D-034)*
- [x] F2 Design system from Figma
- [x] F3 Localization scaffold (EN/UR, RTL)
- [x] F4 Encrypted local database
- [x] F5 Network layer, connectivity, sync queue
- [x] F6 Account screens (SCR-01–06)
- [x] F7 Mandatory onboarding + App blocked (SCR-07–08)
- [x] F8 Push notifications *(checked on the emulator in all three app states; the real-phone check is still to do, see above)*
- [x] F9 Trusted contacts (SCR-16–19) *(checked on two emulators; the real-phone check is still to do, see above)*
- [x] F10 Home shell *(Android, D-032; the first iOS build is paused, D-034)*

### Phase 3 · M1 Emergency Activation (6 % → 48 %)
- [x] E1 Manual SOS (hold 2 s) + emergency state
- [x] E2 Emergency active screen + "I'm safe"
- [x] E3 Safety check + escalation *(on time in the background needs J3's foreground service, D-036)*
- [x] E4 Hardware SOS (Android) *(checked on the emulator; the locked-phone check on a real phone is still to do, see above)*
- [x] E5 Discreet activation *(B-1: a triple tap on the Home greeting, D-038)*

### Phase 4 · M4 Emergency Communication (6 % → 54 %)
- [x] C1 Alert orchestration (push / SMS / queue)
- [x] C2 Push alerts + contact's emergency screen *(checked on two emulators; the real-phone check is still to do, see above)*
- [x] C3 SMS fallback with Google Maps link *(checked on two emulators; the real-phone check is still to do, see above)*
- [x] C4 Retry + alert status
- [x] C5 Emergency location sharing *(in the background through the Kotlin `location` service, D-043)*

### Phase 5 · M3 Smart Journey Monitoring (6 % → 60 %)
- [x] J1 Map and destination *(B-3: (a) Mapbox's Search Box API, D-044)*
- [x] J2 Route at journey start
- [x] J3 Location tracking (foreground service) *(checked on the emulator; the real-phone check is still to do, see above)*
- [x] J4 Deviation, ETA, delay detection *(checked on the emulator; the real-phone check is still to do, see above)*
- [x] J5 Active journey screen, ending, sync *(checked on the emulator; the real-phone check is still to do, see above)*
- [x] J6 Module tests and polish *(both integration tests pass on the emulator, D-049; the real-phone run is still to do, see above)*

### ✅ CHECKPOINT 60 %: complete backend + M1 + M4 + M3, demo script passes on real phones

### Phase 6 · M6 Evidence and Incidents (6 % → 66 %)
- [ ] I1 Incident list and details  · [ ] I2 Add details *(decide B-2)* · [ ] I3 Sharing + privacy overview · [ ] I4 Tests

### Phase 7 · M2 Risk Detection + backup (8 % → 74 %)
- [ ] R1 Rule-based scoring *(decide B-9)* · [ ] R2 On-device learning · [ ] R3 Low battery · [ ] R4 Profile backup/restore · [ ] R5 Tests

### Phase 8 · M5 SOS Voice (7 % → 81 %)
- [ ] V1 Signaling + TURN · [ ] V2 Push-to-talk screen · [ ] V3 Auto-join + failure handling · [ ] V4 Tests

### Phase 9 · M7, Settings, Language (5 % → 86 %)
- [ ] P1 Status + recovery · [ ] P2 Settings screens · [ ] P3 Urdu translation · [ ] P4 Tests

### Phase 10 · Admin dashboard (7 % → 93 %)
- [ ] A1 Setup + admin sign-in *(decide B-5)* · [ ] A2 Users · [ ] A3 Health + stats · [ ] A4 Logs + defaults · [ ] A5 Tests

### Phase 11 · Deployment (4 % → 97 %)
- [ ] D1 Production server *(needs VM, domain; B-6)* · [ ] D2 Deploy, rollback, backups · [ ] D3 Monitoring · [ ] D4 Release builds *(Apple, Codemagic)* · [ ] D5 Production smoke test

### Phase 12 · Final testing and SRS handoff (3 % → 100 %)
- [ ] Q1 Full test run · [ ] Q2 Screenshots + traceability · [ ] Q3 SRS handoff (DECISIONS Section D)

---

## 10. Session log (latest 5; older ones in `docs/SESSION_LOG.md`)

- **2026-12-10 · J3:** Merged PR #39 (J2). Location tracking during a journey: while a journey is active the phone reads the location at its start and then every 15 s (A5.6), one reading at a time, and keeps each point in JourneyLocations on the phone only (FR-20); a reading without a fix in 10 s, or not reported as valid (coordinates out of range, unknown accuracy), is skipped and the next tries again (FR-15, UC-06 E1). C5's Kotlin `LocationService` keeps it going in the background through a new `BackgroundLocationKeeper`, which holds the emergency's and the journey's needs, so ending one never stops the other; one neutral notification ("PINGO is running") serves both. The journey is read from the phone's database and followed on each change, so it resumes after an app or phone restart; sign-out stops it. Telling the user when location is off during a journey waits for SCR-11 (`TODO(J5)`). A debug-only `/dev/journey` screen shows the trail's gaps. 1,041 tests (55 new); 59 mutations: 53 caught, 1 more after a new test, 1 by the tracking tests, 1 once written right, 2 settled by simpler code, 1 equivalent. On the Android 16 emulator: 15 minutes with the screen off kept 62 points, largest gap 15 s; a safety check with Settings in front escalated exactly 60 s after it started; "I'm safe" left the journey tracked; after `adb reboot` points resumed without opening the app (the first, overloaded boot after the computer shut down kept none until the app was opened; added to the real-phone check). Test account deleted. D-046. Next: J4.
- **2026-12-10 · J4:** Merged PR #40 (J3). Journey monitoring: after each reading the phone checks the journey against the route kept at its start, offline. A place more than the user's deviation threshold (100 m) from the route for 3 readings in a row starts a `route_deviation` safety check, once per time off the route; a single GPS jump never counts. The arrival time is the rest of the route at the planned pace, after each reading (`journeyProgressProvider`, for SCR-11 in J5); beyond the planned arrival by the delay threshold, a `journey_delay` check, once per journey, never at the destination. The backend refuses a safety check of a journey it doesn't have, so the journey's summary is now queued at the start (API-10). The emulator found that a restart asked again (in memory only; unanswered, it escalated): the monitoring now goes on from the journey's RiskEvents and trail on the phone, with no schema change. Tests use recorded GPS traces on an Islamabad test route. 1,119 tests (78 new); 84 mutations: 77 caught, 5 more after new tests, 1 settled by simpler code, 1 equivalent. On the Android 16 emulator, delay threshold 5 min, app in the background: 300 m off the route, the check came at the third reading (32 s), with none more in 4 minutes; the delay check 5 min 15 s after the start; after restarts, neither was asked again. Test account deleted. D-047. Next: J5.
- **2026-12-10 · J5:** Merged PR #41 (J4). Active journey screen, ending and sync: SCR-11 (from the team's Figma screenshot) shows the route kept at the start with the user and the destination, where to, On route or Off route (grey, as red is for SOS only), the arrival time and the distance left; an offline strip; a note with Open phone settings when location is off for the app; End journey beside a small SOS (held 2 s, as on Home). The Journey tab shows SCR-11 while a journey goes on, else SCR-10; Start monitoring opens it, "I'm safe" on a check returns to it (SRS 4.5), and Home's card says "Journey active" with View journey. End journey asks to confirm (not in the Figma; the team can drop it), keeps the end time once, stops tracking, goes Home and queues the ended summary under the journey's ID, so the backend always gets the journey before its checks. The emulator found SCR-11's Mapbox map never started after Start monitoring (it took the channel of SCR-10's closing map): it is now built in the screen's first frame. 16 texts in both ARB files. 1,172 tests (53 new); 61 mutations: 50 caught, 9 more after new tests, 1 on its own run (the Flutter tool hung), 1 once written to compile. On the Android 16 emulator: offline, a deviation check answered "I'm safe" returned to SCR-11 Off route; ended offline, the summary (`ended`) and the check reached the backend about 2 s after reconnecting; a journey left at its start escalated its delay check on time; with location revoked, the note showed, and the app was blocked once the journey ended. Test account deleted. D-048. Next: J6.
- **2026-12-11 · J6:** Merged PR #42 (J5). Journey module tests: the missing widget tests (SCR-10 and SCR-11 meet the tap target, label and contrast guidelines, also offline and with location off; SCR-12 shows each reason's words). An on-device integration test (`integration_test`, A3.14) runs the app's screens, services, timers and an SQLCipher file in real time, with J4's `offRouteTrace` replayed as a simulated drive (DEP-7): SCR-10 → Start monitoring → the `route_deviation` check at the 8th reading → no answer → the emergency 60.03 s later (trigger `safety_check`); then 20 SOS holds. On the Android 16 emulator (debug): PER-2 gaps 14.96 to 15.00 s; PER-3 10 to 208 ms per reading (the first reads the journey), 62 ms to the check; PER-1 20 of 20 within 129 to 163 ms of the hold's end; USE-2 within 205 ms. Results in `docs/test-results/`. Two flaky runs fixed in the test (the emulator's keyboard still closing; the 60 s now timed from the check's start). 1,177 tests (5 new); 6 mutations, all caught. No app code changed. D-049. Next: the 60 % checkpoint demo on real phones, and I1.
- **2026-12-22 · Report:** Implementation report generated (docs/report).
