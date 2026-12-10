# Decisions Log

This file records every decision made during development, so the team can explain each one in the viva and finish the pending SRS sections afterwards.

**How Claude Code uses this file**

1. Before a step that needs a decision, check Sections A and B.
2. If the item is still **Proposed** or **Open**, STOP and ask the team. Never pick a value silently.
3. When the team answers, update the item's status here and add an entry to Section C.
4. If the decision changes or completes any SRS text, add it to Section D.

Status values: **Proposed** (developer suggestion, waiting for the team) · **Open** (the team must choose) · **Confirmed** (the team agreed) · **Replaced** (the team chose something else; the new choice is written next to it).

---

## A. Proposed choices to confirm before coding (step S3)

The SRS fixes the stack and pins the main packages in **5.2** (baseline checked on 20 Oct 2026; "exact versions are pinned when development starts"). The items below are **not** in the SRS and need the team's yes or no. Each one was picked to stay simple and easy to defend in the viva.

### A1. Package versions

| ID | Proposal | Status |
|---|---|---|
| A1.1 | Start from the SRS 5.2 versions: firebase_auth 7.0.0, firebase_core 5.0.0, firebase_messaging 17.0.0, Firebase JS SDK 13.0.0, firebase-admin 14.5.0, mapbox_maps_flutter 3.33.0, flutter_webrtc 1.6.2+hotfix.4, socket.io 4.8.4, socket_io_client 3.1.6, drift 2.35.2, sqlite3 3.7.1 (SQLCipher source). At S1, check each for a newer patch release. Pin the exact versions used and update SRS 5.2 if any changed. **S1 check (2 Dec 2026), latest releases:** newer **patch** only: firebase-admin 14.5.1, drift 2.35.4. Newer **minor**: Firebase JS SDK 13.4.0, firebase_auth 7.1.0, firebase_core 5.2.0, firebase_messaging 17.1.0, mapbox_maps_flutter 3.36.0, flutter_webrtc 1.7.0, sqlite3 3.9.2. Unchanged: socket.io 4.8.4, socket_io_client 3.1.6. **Team to decide at S3:** take the two patches only (suggested), or the minors too. Versions are pinned when installed (B1, F1). | Confirmed (S3): patches only. Pin firebase-admin **14.5.1** and drift **2.35.4**; every other package stays at its SRS 5.2 version. **J1 (team, 9 Dec 2026):** mapbox_maps_flutter **3.36.1**, with its three parts (`_mobile`, `_platform_interface`, `_web`) pinned to the same release: every 3.33.x to 3.35.x release loads Kotlin Gradle plugin 1.8.22 in its Android build, which fails with Flutter 3.50.2's built-in Kotlin, and 3.33.0 accepts newer parts that no longer compile with it (D-044). |

### A2. Backend libraries (Node.js 24 + Express 5 + TypeScript)

| ID | Purpose | Proposal | Why | Status |
|---|---|---|---|---|
| A2.1 | Database access | `pg` (node-postgres) with plain parameterized SQL in repository classes | No ORM to learn or explain; full control of the SQL schema from 4.4 | Confirmed |
| A2.2 | Migrations | `node-pg-migrate` | Plain SQL migrations with up and down steps | Confirmed |
| A2.3 | Request validation and API docs | `zod` schemas, with the OpenAPI document generated from them (`@asteasolutions/zod-to-openapi`) | One source for validation and docs, so they can't drift apart (MNT-3) | Confirmed |
| A2.4 | Logging | `pino` | Structured logs with levels; fields can be redacted (SEC-8) | Confirmed |
| A2.5 | HTTP hardening | `helmet` and `cors` (dashboard origin only) | Standard security headers | Confirmed |
| A2.6 | Scheduled jobs | `node-cron`, inside the backend service | Health checks every 5 min (AVL-1) and daily log deletion (90 days), with no extra container | Confirmed |
| A2.7 | Tests | Vitest + Supertest; a real PostgreSQL 18 in Docker for repository tests | Fast TypeScript tests; the database rules are tested for real | Confirmed |
| A2.8 | Code quality | ESLint (typescript-eslint, strict) + Prettier; TypeScript `strict: true` | Consistent, smell-free code | Confirmed |
| A2.9 | Signaling tests | `socket.io-client` 4.8.4, a **development dependency only** (never in the server build) | Tests connect to the real Socket.IO server the way a phone does, so connection checks, joining and passing messages are tested for real (step B9) | Confirmed |

### A3. Mobile libraries (Flutter)

Platform plugins are added to SRS 5.2 once confirmed (5.2 note: *"If the team picks a Flutter plugin for any of these during development, it is added to this table then."*).

| ID | Purpose | Proposal | Why | Status |
|---|---|---|---|---|
| A3.1 | State management and dependency injection | `flutter_riverpod` | One library for both; easy to test with overrides | Confirmed |
| A3.2 | Navigation | `go_router` | Declarative routes, redirects for sign-in, onboarding and App blocked | Confirmed |
| A3.3 | HTTP client | `dio` | Interceptors for the ID token and error mapping | Confirmed |
| A3.4 | Secure key storage | `flutter_secure_storage` | Database key in Android Keystore / iOS Keychain | Confirmed |
| A3.5 | Connectivity | `connectivity_plus` | Connection status (FR-42, FR-49) | Confirmed |
| A3.6 | Location | `geolocator` | Foreground and background location | Confirmed |
| A3.7 | Permissions | `permission_handler` (Kotlin code only for the two Android settings it doesn't cover) | Onboarding checks (FR-50, FR-55) | Confirmed |
| A3.8 | Battery | `battery_plus` | Low-battery level (FR-46) | Confirmed |
| A3.9 | Picking a phone contact | `flutter_contacts` | Add contact (FR-52) | Confirmed |
| A3.10 | Local notifications | `flutter_local_notifications` | Showing pushes in the foreground; the safety check over the lock screen | Confirmed |
| A3.11 | IDs | `uuid` | IDs generated on the phone for idempotent sync | Confirmed |
| A3.12 | Localization | `flutter_localizations` + `intl` (ARB files) | English and Urdu, right-to-left (UI-6) | Confirmed |
| A3.13 | Background journey service | A small Kotlin foreground service that keeps the app's Dart code running (`PowerButtonService`, D-037); J3 keeps a journey running the same way, adding the `location` service type | ADR-13 needs an ongoing notification while a journey runs; the team chose the Kotlin service at E4 | Confirmed (E4, D-037) |
| A3.14 | Tests and lint | `flutter_test`, `mocktail`, `integration_test`; `flutter_lints` plus stricter rules | Standard Flutter tooling | Confirmed |
| A3.15 | Phone numbers in international form | `phone_numbers_parser` | Phone contacts are often saved without the country code (0301 2345678); it converts them with the country of the user's own number and rejects invalid numbers (FR-52, CLAUDE.md §4.13) | Confirmed (team, F9) |
| A3.16 | Sending SMS on the phone | No plugin: Kotlin `SmsManager` on Android (sends and reports sent or failed); on iOS the system message composer, pre-filled for the user to send (CLAUDE.md §7). Both behind one interface in `lib/core/platform/` | FR-52 invites, later FR-23 fallback (C3); the plugins that send directly are thinly maintained and most don't report the result | Confirmed (team, F9) |

### A4. Admin dashboard libraries (React + Vite + TypeScript)

| ID | Purpose | Proposal | Status |
|---|---|---|---|
| A4.1 | Routing | `react-router` | Confirmed |
| A4.2 | Tests | Vitest + React Testing Library | Confirmed |
| A4.3 | UI components | Decided at A1 together with B-5 (admin screen designs) | Open (A1) |

### A5. System default values and limits

The SRS (BR-2, FR-51, 4.4 SystemDefaults) says these values have **system defaults** that users can change and admins can set, but it gives a number only for the low-battery level (**15 %**, FR-46). The rest need the team's decision.

| ID | Setting | Proposed default | Proposed allowed range | Note | Status |
|---|---|---|---|---|---|
| A5.1 | Safety check response time | 60 s | 15–300 s | Countdown on the safety check (FR-5, FR-6) | Confirmed |
| A5.2 | Route deviation threshold | 100 m | 50–1000 m | 100 m is also the example used in the SRS's UT-04 | Confirmed |
| A5.3 | Journey delay threshold | 10 min | 5–120 min | Beyond the expected arrival time (FR-18) | Confirmed |
| A5.4 | Low-battery level | **15 %** (from the SRS) | 5–50 % | FR-46 | Confirmed (default from the SRS; range at S3) |
| A5.5 | Deviation confirmation | 3 readings in a row beyond the threshold | — | FR-16: "a single reading beyond it shall not be identified as a deviation" | Confirmed |
| A5.6 | Location interval during a journey | 15 s | — | PER-2 requires ≤ 30 s | Confirmed |
| A5.7 | Location sharing interval during an emergency | 15 s | — | C5 | Confirmed |
| A5.8 | Retry waits (queue and alerts) | 5 s, doubling each time, maximum 5 min, no limit on attempts | — | FR-25, FR-45: retry until it succeeds | Confirmed |
| A5.9 | Hardware SOS pattern (Android) | Power button pressed **3 times within 3 seconds** | — | FR-2 says only "configured pattern, such as a power-button multi-press". 3 presses avoids Android's own 5-press Emergency SOS and the double-press camera shortcut. Android apps can only see the presses as screen on/off events. | Confirmed |
| A5.10 | Invite code | 8 characters, letters and digits without look-alikes (0/O, 1/I), single use, no expiry | — | FR-52, API-09; the SRS doesn't mention expiry, so none is added | Confirmed |
| A5.11 | TURN credential lifetime | 1 hour; the app asks for new ones when it reconnects | — | API-22 "short-lived" | Confirmed |
| A5.12 | Learned-profile backup encryption | PBKDF2-HMAC-SHA256 (600,000 iterations, random 16-byte salt) and AES-256-GCM, done on the phone with the `cryptography` package | — | FR-58, BR-19; the parameters go into SRS 5.1 | Confirmed (S3); recheck the parameters at R4 |

---

## B. Open decisions: Claude Code must ask the team at the step shown

| ID | Decision needed | Blocks step | What the SRS says now | Options to offer | Status |
|---|---|---|---|---|---|
| B-1 | Which **discreet activation** action to build (FR-3) | E5 | FR-3 defines what it must do but not which action | The team names the action | Decided (D-038): a quick triple tap on the greeting on Home |
| B-2 | **Photo evidence** in incident details | I2 | FR-38 and UC-11: typed text only, no photos. Scope (Out of Scope) says "typed text and captured photos only". | (a) text only, as FR-38; (b) text plus photos from the phone gallery; (c) text plus camera photos. If (b) or (c), FR-38, the Evidence entity, API-13, storage and Out of Scope all change. | Open (deferred by the team on 22 Oct 2026) |
| B-3 | **Destination search** on Start journey (SCR-10) | J1 | SCR-10 has "Destination search", but 5.2 lists only Mapbox Maps SDK and the Directions API | (a) add Mapbox's search/geocoding API (Mapbox stays the only map provider); (b) the user taps the destination on the map, with no search | **Decided (team, 9 Dec 2026): (a)**, Mapbox's Search Box API (D-044) |
| B-4 | How "**failed sync requests**" is counted for admin statistics (API-31) | B11 | API-31 lists it but doesn't define it | (a) sync requests that reached the backend and failed (4xx or 5xx); simplest, no API change. (b) the app also reports how many operations are waiting in its queue, which needs a new field in `PUT /me`. | Decided (D-020): option a |
| B-5 | **Admin dashboard screens**: no Figma designs exist | A1 | 5.4 summary mentions the admin dashboard UI; no admin FRs or use cases (left out on purpose) | (a) the team designs them in Figma first; (b) build a simple, consistent layout directly from the API list | Open |
| B-6 | **Cloud provider**, **domain name** and **HTTPS certificate** source | D1 | "Cloud provider to be selected; region chosen by latency from Pakistan" (2.1, DEP-3, 4.2, 5.5) | Team chooses the provider and domain; certificate from Let's Encrypt (free, auto-renewing) is suggested | Open |
| B-7 | **Git host** and **CI tool** | S1 | 5.5: tests run before each merge; no tool named | If GitHub, GitHub Actions runs lint and tests on each pull request | Decided (D-006): GitHub, private repo; GitHub Actions |
| B-8 | **App ID / bundle ID** and the **app name** shown on the phone | F1 | Product name is the full title; the Figma may show a shorter name | Team chooses | Decided (D-022): `com.fyp.safetysystem`, PINGO |
| B-9 | **Risk scoring** indicators, weights, threshold and the **learning method** (M2) | R1, R2 | FR-7 to FR-12, ADR-12 describe what, not the numbers | Developer prepares a short proposal at R1 for the team to approve; it feeds SRS 5.1 | Open (R1) |
| B-10 | Figma file link | F2 | — | Team shares the final Figma file | Open (F2) |

---

## C. Decision log

One entry per decision, newest at the bottom. Every entry says which SRS text it affects, so Section D stays complete.

```
### D-000 · <short title>
- Date: YYYY-MM-DD · Step: <step ID> · Decided by: team / developer (confirmed by team)
- Decision: <what was decided>
- Reason: <one or two lines>
- SRS impact: <section IDs, or "none">
```

### D-001 · Development environment
- Date: 2026-12-02 · Step: — · Decided by: team
- Decision: Code is written in **Visual Studio Code** by **Claude Code**. Android Studio stays installed only to provide the Android SDK and emulators (and to sign Android builds if needed). iOS builds use Codemagic, as before.
- Reason: Team's instruction for the development phase.
- SRS impact: 2.3 (build environment row) and 5.5 (Development environment: "Flutter app in Android Studio").

### D-002 · Major modules for the 60 % checkpoint
- Date: 2026-12-02 · Step: — · Decided by: developer; confirmed at S3 (2026-12-02)
- Decision: **M1 Emergency Activation, M4 Emergency Communication, M3 Smart Journey Monitoring**, on top of the complete backend.
- Reason: M1 is the core purpose; M4 makes the SOS reach someone and shows the push/SMS fallback; M3 shows proactive detection and offline monitoring. Together they form one end-to-end demo. M2 needs M3's journey data first; M5 depends on deployed TURN infrastructure. (Full reasoning in `README.md`.)
- SRS impact: 4.7 Sprint Plan.

### D-003 · Development order
- Date: 2026-12-02 · Step: — · Decided by: team (backend first) and developer (module order)
- Decision: Backend complete → mobile foundation → M1 → M4 → M3 → **checkpoint** → M6 → M2 → M5 → M7 completion, Settings and Language → admin dashboard → deployment → final testing.
- Reason: Team's instruction to build the backend completely first; module order follows dependencies.
- SRS impact: 4.7 Sprint Plan.

### D-004 · Code architecture
- Date: 2026-12-02 · Step: — · Decided by: developer; confirmed at S3 (2026-12-02)
- Decision: Backend: a modular monolith with routes → controller → service → repository per feature, external services behind interfaces, one composition root. Mobile: feature-first clean architecture (data / domain / presentation), platform code behind interfaces in `core/platform`.
- Reason: Matches the modular, layered architecture in SRS 4.2; each layer can be tested on its own; easy to explain in the viva.
- SRS impact: 4.2 (can be mentioned under Architecture Style), 5.1.

### D-005 · SRS snapshot for searching
- Date: 2026-12-02 · Step: — · Decided by: developer
- Decision: `docs/srs/SRS.md` is a Markdown copy of the 2 Dec 2026 Word file, so Claude Code can search requirements by ID instead of reading the whole document. The Word file stays the master copy.
- Reason: Saves tokens and time in each session.
- SRS impact: none.

### D-006 · Git host and CI tool (answers B-7)
- Date: 2026-12-02 · Step: S1 · Decided by: team
- Decision: **GitHub**, one private repository under the developer's personal account; teammates join as collaborators. **GitHub Actions** (`.github/workflows/ci.yml`) runs on every pull request to `main` and every push to `main`: repository checks always, then lint and tests for each app once it exists (backend from B1, mobile from F1, admin from A1).
- Reason: Free private repositories and CI minutes; the GitHub CLI is already installed on the development PC.
- Workflow (one active developer, so no second reviewer): each step is built on its own branch and reaches `main` through a pull request, merged by the developer after reviewing the diff and seeing CI green (SRS 5.5 CI/CD step 1, "merged only after review"). GitHub Free cannot enforce this on a private repository (branch protection needs GitHub Pro, free with the GitHub Student Developer Pack), so it is followed by discipline.
- SRS impact: 5.5 CI/CD (name GitHub and GitHub Actions).

### D-007 · Repository conventions and how they are checked
- Date: 2026-12-02 · Step: S1 · Decided by: developer; confirmed at S3 (2026-12-02)
- Decision: Commit messages follow `<type>(<scope>): <description> [<step ID>]`. One shell script, `.githooks/commit-msg`, checks this both as a local Git hook (enabled once per clone with `git config core.hooksPath .githooks`) and in CI for every commit of a pull request. CI also fails if any tracked file matches `.gitignore`, which catches a secret added with `git add -f`. `.gitattributes` keeps LF line endings for every teammate; `.editorconfig` sets UTF-8, LF and 2-space indents (4 for Kotlin, Gradle, Java, Swift). `.vscode/extensions.json` also recommends the EditorConfig extension, because VS Code ignores `.editorconfig` without it.
- Reason: No new dependency (commitlint or husky would need team confirmation, `CLAUDE.md` §3), and the same rule runs locally and in CI.
- SRS impact: none.

### D-008 · Development infrastructure settings
- Date: 2026-12-02 · Step: S2 · Decided by: developer
- Decision: `infra/docker-compose.yml` pins **postgres:18.7** and **coturn/coturn:4.19.2** (latest releases on 2 Dec 2026). PostgreSQL data lives in the named volume `postgres-data`, mounted at `/var/lib/postgresql` (the path PostgreSQL 18 images expect), and the port is published on 127.0.0.1 only. coturn accepts only credentials derived from `TURN_SHARED_SECRET` (`--use-auth-secret`), runs without TLS in development, and relays on a small UDP range (49160–49200). Every value comes from `infra/.env`; a missing value stops `docker compose` with a message. The default host port for PostgreSQL is **5433**, because 5432 is often used by another PostgreSQL on a development PC (it is on this one).
- Reason: Matches SRS 5.5 (PostgreSQL and coturn in local Docker containers for development) and SED-10 (no open relay). TURN over TLS on 5349 needs the production certificate, so it comes at D1. Phones on the LAN need coturn's `--external-ip`, which is added at V1.
- SRS impact: 5.2 / 5.5 can name the pinned versions (coturn is "current stable release" now).

### D-009 · Section A confirmed (step S3)
- Date: 2026-12-02 · Step: S3 · Decided by: developer (single active developer)
- Decision: Every Section A item is **Confirmed as proposed**, except A1.1, where only the two patch releases are taken (firebase-admin 14.5.1, drift 2.35.4; every other package stays at its SRS 5.2 version). D-002, D-004 and D-007 are confirmed too. Two items stay open by design: A3.13 (background journey service, decided at J3) and A4.3 (admin UI components, decided at A1). A5.12 (backup encryption) is rechecked at R4.
- Reason: The proposals were chosen to be simple and easy to explain in the viva. Taking only patch releases keeps SRS 5.2 almost unchanged.
- SRS impact: 5.2 (firebase-admin 14.5.1, drift 2.35.4; add the confirmed Flutter plugins from A3), BR-2 and 4.4 SystemDefaults (default values from A5).

### D-010 · Backend scaffold choices (step B1)
- Date: 2026-12-03 · Step: B1 · Decided by: developer
- Decision:
  - **Pinned versions** (latest on 3 Dec 2026): express 5.3.0, helmet 8.3.0, pino 10.4.0, zod 4.6.7; for development: vitest 5.1.2, supertest 7.3.2, eslint 10.16.0, typescript-eslint 8.74.0, prettier 3.10.2. The type definitions (`@types/node` 24, `@types/express`, `@types/supertest`) and the ESLint companions (`@eslint/js`, `eslint-config-prettier`) count as part of A2.7 and A2.8. Docker base image **node:24.23.0-alpine**. Other A2 packages are installed at the step that first uses them (pg and node-pg-migrate at B2, firebase-admin at B3, and so on).
  - **TypeScript 6.0.3, not 7.0.2.** typescript-eslint 8.74 (A2.8) supports only TypeScript below 6.1, so TypeScript 7 would break the type-aware lint rules. Move to 7 when typescript-eslint supports it.
  - **No TypeScript runner.** Node.js 24 runs `.ts` files directly, so `npm run dev` is `node --watch --env-file=.env src/server.ts`: no tsx, nodemon or dotenv. This needs syntax that Node can strip (`erasableSyntaxOnly`), so the code uses `as const` objects instead of `enum`, and plain fields instead of constructor parameter properties. `tsc` compiles to `dist/` for the Docker image.
  - **No async-handler wrapper.** Express 5 passes rejected promises to the error handler by itself.
  - **Request validation** is `validateRequest(schema, handler)`. One zod schema covers the route's `{ params, query, body }`, and the controller receives the parsed, typed input. This design was chosen because Express 5 makes `req.query` read-only. Error messages name the invalid fields, never their values.
  - A request body that cannot be read (bad JSON, too large) returns **400 VALIDATION_FAILED**, because SRS 5.3 has no other code for it.
  - `cors` is added at B11 together with the admin routes (A2.5); `helmet` is on from B1.
- Reason: Uses only the confirmed stack and libraries, adds no extra tools, and keeps the code simple to explain.
- SRS impact: 5.2 / 5.5 can list the pinned backend versions (express, pino, zod, TypeScript).

### D-011 · Server database schema and data access (step B2)
- Date: 2026-12-03 · Step: B2 · Decided by: developer
- Decision:
  - **Migrations** are plain SQL files, `backend/migrations/NNNN_<name>.sql`, each with an up part and a down part. They are run by node-pg-migrate 9.0.1 through `src/db/migrate.ts`: `npm run migrate` applies all pending migrations in one transaction, `npm run migrate:down` reverts the latest one, and in the Docker image the command is `node dist/db/migrate.js up`. Also pinned: pg 8.23.1, `@types/pg` 8.23.1.
  - **Enums** are text columns with `CHECK` constraints (SRS 4.4), not PostgreSQL enum types. Every constraint has an explicit name, so later steps can turn it into the right API error (for example `trusted_contacts_owner_phone_number_unique` → 409 CONFLICT).
  - **Safety preferences on `users` are NULL until the user changes them.** NULL means "use the system default" (BR-2; API-02 returns preferences "with defaults applied"), so an admin's new default reaches every user who hasn't chosen their own value. The allowed ranges of A5.1 to A5.4 are `CHECK` constraints on both `users` and `system_defaults`. They are stricter than SRS 4.4's "0 to 100 % battery, other thresholds > 0".
  - **Every foreign key is `ON DELETE CASCADE`.** Deleting an account removes all of that user's rows, including the trusted-contact links where they are the contact. Removing a trusted contact also removes that contact's incident shares and alert records. `security_logs` and `admin_activity_logs` keep user IDs without a foreign key, so their entries outlive the account and are deleted at 90 days (SRS 4.4 Storage and Retention).
  - **Evidence:** a location has coordinates and accuracy exactly when `location_available` is true, so a location without a GPS fix is still recorded. A typed detail needs text that isn't blank, and no location fields. SRS 4.4 says only "Evidence of type location has coordinates"; this adds the `locationAvailable` case.
  - **Other integrity rules:**
    - a trusted contact is `active` exactly when `contact_user_id` (and `accepted_at`) are set;
    - invite codes use the A5.10 alphabet;
    - a risk event has `responded_at` exactly when its outcome is `safe` or `help`;
    - route deviations and journey delays need their journey;
    - an end time is never before its start;
    - emails are unique regardless of letter case;
    - names and other required text can't be blank.
  - **Column types:**
    - coordinates and accuracy are `double precision` (decimal degrees, metres), so pg returns them as numbers;
    - timestamps are `timestamptz`;
    - IDs are `uuid` generated on the phone, except log IDs, which the server generates with `gen_random_uuid()`.

    No attribute of the data dictionary was added or removed. Only timestamps the server itself records (such as `shared_at` and `occurred_at`) default to `now()`.
  - **Data access:**
    - repositories receive a `QueryRunner` (`many`, `one`, `execute`), which works on the whole database or inside `database.transaction(...)`;
    - SQL is written only with the `sql` template tag, which makes every value a numbered parameter;
    - returned rows are parsed with a zod schema.

    This is composition rather than a repository base class (`CLAUDE.md` §5).
  - **Database tests** use `TEST_DATABASE_URL`. Its database name must end in `_test`, because every run drops and recreates it. In CI it is a `postgres:18.7` service container with no password, alive only during the job.
  - **Left to later steps:** making `POST /incidents/{id}/alerts` idempotent per `alertId` (B8); the destination name if the team picks "tap on the map" for B-3 (J1).
- Reason: Follows SRS 4.4 (3NF, IDs from the phone, cascade from User, `CHECK` for every enum, the listed indexes) with the confirmed libraries. The database itself guarantees the rules, so a bug in a service can't store invalid data.
- SRS impact: 4.4 Constraints (A5 ranges; the evidence rule with `locationAvailable`; a NULL preference means the system default), 5.2 (pg, node-pg-migrate).

### D-012 · Authentication, authorization and security logging (step B3)
- Date: 2026-12-03 · Step: B3 · Decided by: developer
- Decision:
  - **Firebase:**
    - the team's project is `fyp1-2a16c`, used through firebase-admin 14.5.1 (A1.1);
    - the backend reads the service account key from the file named in `FIREBASE_SERVICE_ACCOUNT_PATH`;
    - Git and Docker both ignore `*firebase-adminsdk*.json`, so production mounts the key at run time (D1);
    - errors about the key file never quote its contents.
  - **Denied by default.** `buildApp` mounts routers in three groups, so a module can't forget a guard:
    - public: only API-01;
    - user: everything else under `/api/v1`, behind `requireUser`;
    - admin: everything under `/api/v1/admin`, behind `requireAdmin`.

    An unknown path under `/api/v1` answers 401 without a token and 404 with one. An unknown admin path checks the admin claim first.
  - **Token check:** `verifyIdToken` without `checkRevoked`. The signature, expiry, audience and issuer are checked against Google's cached public keys, with no call to Firebase per request. Suspension is checked in the backend's own `users.account_status` on every user request. How a deleted or revoked account is cut off is left to B11: deleting the Firebase user stops token refresh, so its last token expires within an hour.
  - **`requireUser`:**
    - 401 for a missing, malformed, invalid or expired token;
    - 401 when the email isn't verified (FR-53, UC-01 step 4). After the user verifies, the app refreshes its token;
    - 403 for a suspended account;
    - a verified user with no profile yet passes, because API-03 is how they create it.
  - **`requireAdmin`:**
    - checks only the token and the custom claim `admin: true` (exactly `true`);
    - doesn't require a verified email, because only the team sets the claim, and accounts added in the Firebase console start unverified;
    - doesn't require a `users` row.
  - **Firebase errors:**
    - `auth/internal-error` and `auth/invalid-credential` mean the server is misconfigured, so they return 500;
    - every other Firebase Auth error returns 401.

    Firebase reports a failed download of its public keys as `auth/argument-error`, so a Google outage would show as 401s in the security log rather than 500s.
  - **Security log:**
    - one error middleware, placed just before the error handler, records every 401 as `invalid_token` and every 403 as `unauthorized_request`, exactly once, wherever it was thrown (guard or service);
    - it stores the user ID when the token was verified;
    - the endpoint is the method and path, with no query string, cut to 200 characters;
    - if the write fails, the client still gets its 401 or 403 and the failure is logged at ERROR.
  - **Ownership helpers** for services: `assertOwnedBy` for an existing record, and `assertNewOrOwnedBy` for sync PUTs with IDs generated on the phone (BR-13). They throw 403, which is logged. Deciding 404 stays with each service.
  - **Signed-in user:** controllers call `getSignedInUser(request)` to get `{ id, email }` from the token. The email always comes from the token, since API-03 has no email field.
  - **Admin role command:**
    - `npm run admin:grant -- <email>`; in the image, `node dist/integrations/firebase/grant-admin.js <email>`;
    - it keeps the account's other claims, and the role applies after the next sign-in;
    - there's no revoke command, since the plan doesn't ask for one;
    - firebase-admin itself prints a harmless "`fromJSON` is deprecated" notice when the command runs.
- Reason: SRS 4.6, 5.3 (401 and 403 are "logged, SEC-8") and SED-1 to SED-3. With the guards at app level, no route can be left open by mistake. Checking the token locally keeps every request fast and free of a Firebase call.
- SRS impact: 5.3 error table (403 also for a suspended account; 401 also for an unverified email); 4.6 (tokens are checked without a per-request revocation check; suspension is checked in the server database).

### D-013 · Users, preferences and consent API (step B4)
- Date: 2026-12-03 · Step: B4 · Decided by: team (no profile yet) and developer (the rest)
- Decision:
  - **Before the profile exists**, which is the normal state between first sign-in and the Profile screen (the team chose this, keeping SRS 5.3 unchanged):
    - `GET /me` answers 200 `{ profile: null, preferences: <system defaults>, consent: null }`;
    - `PUT /me/preferences` and `PUT /me/consent` answer 400 VALIDATION_FAILED, "Create the profile first (PUT /me)".
  - **`GET /me` response:** `{ profile, preferences, consent }`.
    - The profile holds id, name, email, phoneNumber, language, platform, appVersion and registeredAt. The push token never leaves the server.
    - Preferences are always complete: the user's own value, or else the current system default (BR-2), so an admin's new default reaches every user who kept the default.
  - **`PUT /me`** creates or updates the profile and device.
    - The email always comes from the sign-in token; a client can't set it.
    - `fcmToken` may be null (an iOS build has no push token until APNs is set up at D4).
    - Each save sets `last_active_at`. The registration time and preferences are kept.
    - The name is stored trimmed.
    - If a Firebase account is deleted outside the admin dashboard and the person signs up again with the same email, the old row's unique email makes `PUT /me` fail with 500, logged at ERROR, so the team removes the stale row. This can't happen through the admin dashboard (B11).
  - **`PUT /me/preferences`** needs all four values, each a whole number in its A5 range, and stores all four as the user's own. An empty or missing value is refused (FR-51).
  - **`PUT /me/consent`** creates or replaces the record. `onboardingConfirmedAt` must be ISO 8601 UTC (ending in `Z`). Turning backup off only records the choice: the app deletes the server copy with API-26 (B10, FR-57), and API-24 refuses uploads while backup is off.
  - **Text limits:** the SRS sets none, so these technical limits only keep oversized requests out: name 100 characters, app version 50, push token 4096.
  - **Shared request fields** in `src/core/validation/request-fields.ts`: E.164 phone, UTC timestamp, required text, integer in range. Later modules reuse them.
  - **Module layout:**
    - a `system-defaults` module reads the defaults (B11 adds the admin changes);
    - the users service gets them through that module's service, never its repository.
- Reason: Follows API-02 to API-05, FR-51, FR-53, FR-57 and BR-2 without changing the 5.3 contract. Every request is checked against the 4.4 units and the A5 ranges before it reaches the database, which checks the same rules again.
- SRS impact: 5.3 API-02 to API-05 (the response shapes above; 400 before the profile exists); 4.4 (text limits).

### D-014 · Trusted contacts and invites API (step B5)
- Date: 2026-12-03 · Step: B5 · Decided by: developer
- Decision:
  - **`PUT /contacts/{id}` (API-07)** adds the contact as `invite_pending` with a new invite code, or edits the owner's settings (name, phone number, SOS sharing, voice).
    - The response is the contact, plus `inviteCode` **for as long as the invite is open**, not only on the first PUT. A retried sync (BR-13) or a resend (FR-52) gets the same code; no second row or code is made. Once accepted, the code is never shown again.
    - Refused: the owner's own phone number (400), a number already among the owner's contacts (409, also when an edit changes the number), and another user's contact ID (403, logged as `unauthorized_request`). Two different owners may add the same person.
    - An edit keeps the status: an active contact stays active, and accepting again is not needed.
  - **`GET /contacts` (API-06)** returns exactly the six fields of 5.3, in the order added. No invite code.
  - **`DELETE /contacts/{id}` (API-08):** 204, 404 unknown, 403 another user's. The removed contact's code no longer works (404).
  - **`POST /invites/accept` (API-09)** answers 200 `{ id, ownerName, status: "active", acceptedAt }`, so the contact's app can show whose contact they now are.
    - The code is trimmed and upper-cased first, so a typed `abcd 2345`-style mistake in case or spacing still works.
    - Refused: the owner's own invite (400), an unknown code (404), a code another person used (409). The same person accepting again gets the same 200 answer (a safe retry).
    - Single use is enforced in the database: the accept is one `UPDATE … WHERE contact_user_id IS NULL`, so two people accepting at once give one 200 and one 409 (tested).
  - **Both sides need a profile** (`PUT /me` first), or the request gets 400 "Create the profile first".
  - **`invite_failed` is set only on the phone** (the SMS could not be sent); the server never sets it.
  - **Invite codes** come from an `InviteCodeGenerator` integration: 8 characters from A5.10's alphabet, drawn with `crypto.randomInt`. With about 10¹² codes a clash is very unlikely; if one happens, the unique constraint refuses it (500, logged), and the phone's sync retry gets a new code.
- Reason: Follows API-06 to API-09, FR-52, BR-13 and BR-18 and keeps the 5.3 contract; the extra 403 on API-07 comes from SED-2 ownership. Returning the open code keeps PUT idempotent, which the offline sync relies on.
- SRS impact: 5.3 API-07 ("including inviteCode while the invite is pending"; add 403), API-09 (the response fields above).

### D-015 · Journey and risk event sync (step B6)
- Date: 2026-12-04 · Step: B6 · Decided by: developer
- Decision:
  - **Both endpoints are idempotent PUTs with IDs from the phone (BR-13).** A resend overwrites the same record with the latest values, so a retried sync never makes a duplicate (REL-5). The response is the stored record: its `id` plus the request fields.
  - **`PUT /journeys/{id}` (API-10)** takes the summary only: destination name (up to 200 characters, trimmed), latitude (−90 to 90), longitude (−180 to 180), `startedAt`, `endedAt`, `status`.
    - `endedAt` is always sent: null while `active`, set when `ended` (FR-14). It is never before `startedAt`.
    - Any other field the phone might send, such as a route or a location trail, is ignored and never stored (§4 item 6).
    - Ending a journey is the same PUT with `status: "ended"` and `endedAt`.
  - **`PUT /risk-events/{id}` (API-11)** takes `journeyId`, `incidentId`, `reason`, `occurredAt`, `outcome`, `respondedAt`. The three nullable fields are always sent (null when empty).
    - Rules (the database checks the same ones): a route deviation or journey delay names its journey; `respondedAt` is set exactly when the outcome is `safe` or `help`, and is never before `occurredAt`. `pending` is accepted, so the phone can sync the check when it starts and again when it is answered.
    - **A linked journey or incident must already be on the server** (400 "Sync the journey / incident of this risk event first") and must be the user's own (403, logged).
    - **Input for F5:** the phone's sync queue sends records in the order they were made and does not skip one that fails, so a journey or incident always arrives before its risk events.
  - **Ownership:** another user's journey or risk event ID gets 403 (`unauthorized_request`). The SQL overwrite also applies only to the user's own row (`ON CONFLICT … WHERE user_id = EXCLUDED.user_id`), so even a race can't change another account's record; such a race ends in a logged 500.
  - **Both need the profile first** (400), as in D-014. `UsersService.requireProfile` is now shared by contacts, journeys and risk events.
  - **Incidents module started** with only "who owns this incident", for the risk event check; B7 adds API-12 to API-17.
  - **Logs:** `destinationName`, `destinationLatitude` and `destinationLongitude` were added to the redacted log fields (SEC-8).
- Reason: Follows API-10, API-11, FR-5, FR-14, FR-19, FR-21 and BR-13 and keeps the 5.3 contract (400, 401, 403). Checking the links in the service gives the phone a clear 400 or 403 instead of a database error, and keeps one user's records from pointing at another's.
- SRS impact: 5.3 API-10 and API-11 (the response fields; API-11's 400 includes a journey or incident that isn't synced yet); 5.1 Algorithms, offline queue processing (keep the order, F5).

### D-016 · Incidents, evidence, sharing and the "user is safe" push (step B7)
- Date: 2026-12-04 · Step: B7 · Decided by: developer
- Decision:
  - **`PUT /incidents/{id}` (API-12).** An incident is created once and then only ended.
    - Its trigger and start never change; a resend returns the stored incident (BR-13).
    - **The end is set once** (§4 item 4). A later different `endedAt`, or a stale copy with `endedAt: null`, changes nothing.
    - **The first time the end arrives**, the backend pushes "user is safe" to the owner's **active** contacts with **SOS sharing on** whose phone has a push token. That includes an incident whose first sync is already ended (an emergency that happened offline), so such contacts may also have had the phone's SMS.
    - **Exactly once:** the end is written by one `UPDATE … WHERE ended_at IS NULL`, and only the request that changed the row sends the pushes, even when two requests arrive together (tested).
    - **A refused push** is logged at WARN with counts only (no token, name or text), and the sync still answers 200, because the end is already stored (BR-14). The "safe" push is not retried; alert retries are B8.
  - **Push format** (input for F8 and C2):
    - Pushes are FCM **data messages**: `event` (`user_safe`) plus data (`incidentId`, `ownerName`). The app shows the notification itself, in the receiver's language (A3.10, §4 item 16); the server sends no notification text.
    - Android: high priority. iOS: a background push (`apns-push-type: background`, priority 5), which iOS delivers when the system allows; to revisit at D4 when iOS push is set up.
    - **FCM targeting:** firebase-admin 14.5 marks token-addressed messages as deprecated in favour of Firebase Installation IDs. They still work, and API-03 stores the app's FCM registration token (`fcmToken`), so the server sends to that token; F8 confirms what the app sends. *(F8: the app sends its Firebase installation ID and the server sends with `fid:`, D-030.)*
  - **`PUT /incidents/{id}/evidence/{evidenceId}` (API-13).** Evidence never changes; a resend returns the stored evidence.
    - A **location** has `locationAvailable`, and `latitude`, `longitude` and `accuracyMeters` (≥ 0) are all set when it is true and all null when it is false (FR-36: location unavailable).
    - A **text detail** is 1–2000 characters, stored trimmed. Only `location` and `text_detail` exist; photos are refused (FR-38, B-2 still open).
    - 404 unknown incident; 403 another user's incident (so a contact can't add to an incident shared with them); 400 an evidence ID already used for another of the user's incidents; 403 one used by another user.
  - **`GET /incidents` (API-14):** newest first, each with `evidence` (oldest first) and `shares` (`contactId`, `sharedAt`), for restore and the privacy overview.
  - **`PUT /incidents/{id}/shares/{contactId}` (API-15):** only the owner's own **active** contact (pending 400, another user's contact 403, unknown 404). Sharing again keeps the first `sharedAt`. Response `{ incidentId, contactId, sharedAt }`.
  - **`DELETE …/shares/{contactId}` (API-16):** 204, also when the incident isn't shared with that contact (already in the wanted state, so a retried sync succeeds). 404 unknown incident or contact. **Input for F5:** a DELETE answered 404 means the record is already gone, so the queue drops it.
  - **`GET /shared-incidents` (API-17):** for the signed-in contact, the incidents shared with them, newest first, each once, with `ownerName` and all evidence. Read only: a contact's changes get 403. Removing a contact removes their shares.
  - **Code:** the incidents module has three repositories (incidents, evidence, shares) and a `UserSafeNotification`; `PushSender` is an integration with an FCM implementation. `container.ts` exports `createServices` and `createUserRouters`, so database tests use the production wiring with fakes only for push, invite codes and logging. `text`, `fcmToken` and `deviceToken` were added to the redacted log fields.
- Reason: Follows API-12 to API-17, FR-1, FR-36, FR-38 to FR-41, FR-54, BR-8, BR-11, BR-13 and BR-14 and keeps the 5.3 contract. Treating incidents and evidence as records that are created once makes every resend safe and keeps "set once" simple to explain.
- SRS impact: 5.3 API-12 (the end is set once), API-13 (400 for an evidence ID of another incident), API-14, API-15 and API-17 (response fields), API-16 (204 when not shared); 4.4 Evidence (text detail up to 2000 characters).

### D-017 · Emergency alerts and what contacts see (step B8)
- Date: 2026-12-04 · Step: B8 · Decided by: developer
- Decision:
  - **`POST /incidents/{id}/alerts` (API-18).**
    - Pushes the alert to every **active** contact with **SOS sharing on**, and to no one else (BR-6). The response is 200 with `[{ trustedContactId, emergencyAlertId, status }]`, one entry per selected contact.
    - **One push alert per contact per incident** (SRS 4.4: "one alert to one trusted contact for one incident"), enforced by a unique index. Each request with a new `alertId` is one attempt: `attemptCount` goes up by 1, `lastAttemptAt` is the server's time, and the result is `successful` or `failed` with a reason.
    - **Never sent twice.** A push goes out only if:
      - the contact hasn't received the alert yet (FR-25), and
      - this `alertId` hasn't already tried it (API-18).

      The row keeps the `alertId` that last tried it: a new column `alert_id`, migration 0011. The check and the start of the attempt are a single SQL statement, so a resent request, or two requests at once, sends once (tested). To retry the failed contacts, the phone sends a new `alertId`; contacts already reached are left alone. A late result from an older attempt never overwrites a newer one.
    - `successful` means FCM accepted the push. FCM doesn't report delivery to the phone.
    - **Failure reasons:**
      - `no_device_token`: the contact's phone has no push token yet;
      - `push_refused`: FCM refused the message.

      Both are stored. Each request logs one WARN with counts and reasons only (SED-12). One contact's failure doesn't stop the others (FR-26). The phone then uses SMS for those contacts (FR-22, step C1).
    - **Errors:**
      - 400 `NO_SELECTED_CONTACTS` when no active contact has SOS sharing on. This is a new error code (HTTP 400), the one API-18 names.
      - 400 `VALIDATION_FAILED` when the emergency has already ended (FR-22: alerts only during an active emergency).
      - 404 for an unknown incident; 403 for another user's.
    - **Location:** `latitude`, `longitude` and `accuracyMeters` are all set, or all null when the phone has no location yet, so an alert is never held back. The server pushes the location but doesn't store it. Contacts see the stored location through evidence (API-13, C5).
    - **IDs:** the server makes push alert IDs (`gen_random_uuid()`) because it creates these records. This is an exception to "IDs come from the phone" (D-011).
  - **Alert push format** (input for C2):
    - an FCM data message with `event` = `emergency_alert`;
    - data: `incidentId`, `ownerName`, and `latitude`, `longitude` and `accuracyMeters` as text (left out when there is no location);
    - delivered as in D-016: Android high priority, iOS background push;
    - the app shows the text in the receiver's language.
  - **`PUT /emergency-alerts/{id}` (API-19)** syncs an SMS alert under the phone's ID; `channel` must be `sms`. The latest sync wins (BR-13). The response is the alert.
    - **Status rules:**
      - an attempt has a time: `attemptCount` is 0 exactly when `lastAttemptAt` is null;
      - `successful`, `failed` and `retrying` need at least one attempt;
      - only `failed` and `retrying` carry a `failureReason` (1–500 characters).
    - **Errors:**
      - 400 if the incident or contact isn't synced yet; 403 if either is another user's;
      - 403 for another user's alert ID;
      - 400 for an ID already used by a push alert, or by an alert of another incident or contact.
  - **`GET /incidents/{id}/alerts` (API-20):** every alert of the user's incident, push and SMS, oldest first, with `id`, `incidentId`, `trustedContactId`, `channel`, `status`, `attemptCount`, `lastAttemptAt`, `failureReason` and `createdAt`. 404 for an unknown incident; 403 for another user's.
  - **`GET /emergencies` (API-21)** is for the signed-in contact. It lists the emergencies that haven't ended of users who have this person as an active contact with SOS sharing on, newest first.
    - Each entry has `userName`, `incidentId`, `startedAt` and `latestLocation` (`latitude`, `longitude`, `accuracyMeters`, `recordedAt`).
    - `latestLocation` is the newest location evidence with coordinates. A location recorded as unavailable is skipped, so the last known one stays (FR-24). It is null until one arrives.
    - No typed details and no location history. Turning SOS sharing off hides the emergency at once (BR-7).
  - **Code:**
    - a new `emergency-alerts` module;
    - the contacts service now provides the SOS recipients (with link IDs) and the users who chose a given contact;
    - the users service provides push tokens and names by user;
    - the incidents service provides the user's own incident and the active incidents with their latest location;
    - `assertSyncedAndOwnedBy` moved into the shared ownership helpers;
    - `latestLocation` was added to the redacted log fields.
- Reason: Follows API-18 to API-21, FR-22 to FR-27, BR-5 to BR-7, BR-13 and SED-12, and keeps the 5.3 contract. One row per contact matches SRS 4.4, which has one alert per contact and incident with an attempt count. Making the check and the attempt one statement keeps "never twice" true through retries and simultaneous requests.
- SRS impact:
  - 4.4 EmergencyAlert gains `alertId` (UUID, push alerts only).
  - 5.3 API-18: 400 for an ended emergency, a location that may be null, the response fields.
  - 5.3 API-19: the status rules and the 400 for a reused ID.
  - 5.3 API-20 and API-21: the response fields.
  - 5.3 error table: adds `NO_SELECTED_CONTACTS`.
  - 5.1 Algorithms, alert channel choice and retry: input for C1 and C4.

### D-018 · TURN credentials, voice sessions and signaling (step B9)
- Date: 2026-12-04 · Step: B9 · Decided by: developer; the team confirmed A2.9
- Decision:
  - **`GET /voice/turn-credentials` (API-22)** uses coturn's shared-secret scheme (`--use-auth-secret`), so the server stores nothing.
    - `username` is `<expiry as Unix seconds>:<userId>`, and `credential` is the base64 HMAC-SHA1 of the username, keyed with the shared secret.
    - The credentials last **1 hour** (A5.11); `expiresAt` is that time in ISO 8601 UTC. `urls` are the TURN addresses from the config.
    - The shared secret stays on the server (SED-10). It is the same value as `TURN_SHARED_SECRET` in `infra/.env`.
    - **Checked live:** coturn relayed traffic with issued credentials and refused a wrong credential.
  - **Config:** `TURN_SHARED_SECRET` (at least 16 characters) and `TURN_URLS` (comma-separated `turn:`/`turns:` addresses). The server refuses to start without them.
    - Phones on Wi-Fi need the PC's LAN address in `TURN_URLS`, and coturn needs `--external-ip` (step V1).
  - **`PUT /voice-sessions/{id}` (API-23)** records a session under the phone's ID: `incidentId`, `startedAt`, `endedAt` (null while it runs; not before `startedAt`) and `outcome` (`connected`, `failed`). The response is the session with `startedBy`. No audio or other fields are kept (PRV-2).
    - **Who may record:** the incident's owner, or that owner's active contact with SOS voice on (FR-29, FR-31). A session can be recorded after the emergency has ended, so the outcome of the last session is not lost.
    - The latest sync wins (BR-13). Only the user who started a session can change it.
    - **Errors:**
      - 400 if the incident isn't synced yet;
      - 400 if the ID already belongs to a session of another incident;
      - 403 if the user isn't allowed, or the ID is another user's session.
  - **Signaling (SRS 5.3 Voice Signaling)** uses Socket.IO 4.8.4 in the same service.
    - The path is `/api/v1/socket.io`, so one proxy rule covers REST and WebSockets. Messages are limited to 64 KB.
    - **Connecting:** the phone sends its token in the connection's `auth.token`. The same checks as REST apply: 401 for a missing, invalid or expired token or an unverified email, 403 for a suspended account. Each refusal is one SecurityLog row with the endpoint `SOCKET connect`. The refusal's `data` is `{ code, message }`.
    - **Replies:** every event is answered with `{ ok: true, ... }` or `{ ok: false, error: { code, message } }`, using the 5.3 error codes. A refused event (401/403) is logged as `SOCKET <event>`.
    - **Events:**
      - `join { incidentId }`: allowed for the owner and that owner's active contacts with SOS voice on. Refused with 404 for an unknown incident, 403 for anyone else, and 400 once the emergency has ended. The reply lists the others already in the session (`peers: [{ peerId, userId }]`). The others get `join { incidentId, peerId, userId }`. Joining again changes nothing and tells no one.
      - `offer { incidentId, to, sdp }`, `answer { incidentId, to, sdp }`, `ice-candidate { incidentId, to, candidate: { candidate, sdpMid, sdpMLineIndex } }`: passed only to the connection `to` in the same session. The receiver gets the same fields plus `from` and `userId`. Refused with 403 if the sender hasn't joined, and 404 if `to` isn't in the session.
      - `leave { incidentId }`: the others get `leave { incidentId, peerId, userId }`. A lost connection sends the same to every session it was in (FR-33).
    - Each incident's session is one room. The server only passes these messages along. The voice goes between the phones (through the TURN relay when needed), and nothing is recorded (PRV-2).
  - **Code:**
    - a new `voice` module (REST and signaling);
    - `core/realtime` for socket sign-in and the shared event handling;
    - `integrations/turn` (credential issuer) and `integrations/clock`;
    - the contacts service tells whether a contact may use SOS voice;
    - the incidents service finds an incident by ID;
    - the token and account checks of `requireUser` are shared with sockets;
    - `credential`, `sdp` and `candidate` were added to the redacted log fields.
  - **Dependencies:** `socket.io-client` (A2.9) brought a `ws` version with a known issue, so `package.json` pins it to 8.23.1 through `overrides`. `npm audit` reports no issues.
- Reason: Follows API-22, API-23, FR-28 to FR-33, SED-10 and PRV-2, and the 5.3 Voice Signaling events. The shared-secret scheme gives short-lived TURN credentials without storing any. Checking who may join on the server means only the user and contacts they chose for voice can reach the session.
- SRS impact:
  - 5.3 API-22: how the credentials are made, and the 1-hour lifetime.
  - 5.3 API-23: the 400 cases, and that only participants may record.
  - 5.3 Voice Signaling: the path, the token in `auth.token`, the event fields, the reply format, the join rules and the `leave` on a lost connection.
  - 5.2: adds `socket.io-client` 4.8.4 as a test-only dependency.

### D-019 · Learned-profile backup (step B10)
- Date: 2026-12-04 · Step: B10 · Decided by: developer
- Decision:
  - **`PUT /me/profile-backup` (API-24)** stores `backupCiphertext` and `keyDerivationSalt` exactly as the phone sent them, replacing the previous backup (one per user). The response is 200 `{ updatedAt }`, the server's time in ISO 8601 UTC.
    - **403 while backup is off** (FR-58, BR-19), and also before the user has a consent record, because backup is off by default. Like every 403, it is one SecurityLog row.
    - **Backup on is checked in the same SQL statement that stores the backup.** That statement locks the consent row until the backup is stored, so turning backup off waits for an upload in progress (tested). The phone then deletes the copy with API-26 (D-013), and nothing is uploaded after that.
  - **`GET /me/profile-backup` (API-25)** returns both values in base64, exactly as uploaded, or 404 when there is none. It works whatever the current setting is, so a new phone can restore it.
  - **`DELETE /me/profile-backup` (API-26)** returns 204 whether or not there was a backup, so a resent request does no harm.
  - **Validation:** both values must be standard base64 (with padding). Sizes are checked once decoded:
    - `backupCiphertext`: 1 byte to 64 KiB;
    - `keyDerivationSalt`: 16 to 64 bytes. A5.12 uses 16.

    The SRS sets no limit. 64 KiB keeps the request under the 100 KB JSON body limit. **Recheck it at R4**, when the profile format is known. Any other field, such as a passphrase sent by mistake, is dropped and never stored (PRV-4).
  - **Code:** a new `profile-backups` module. The SRS names the "user service" as the component. A separate module keeps the users module small. Its one SQL statement reads the users module's `consents` table, like the emergency-alerts repository reads `incidents`. `backupCiphertext` and `keyDerivationSalt` were added to the redacted log fields.
- Reason: Follows API-24 to API-26, FR-58, BR-19, PRV-4 and SED-11, and keeps the 5.3 contract. Checking the setting and storing in one statement means an upload can't land after the user turns backup off.
- SRS impact:
  - 5.3 API-24: base64 with the size limits, and 403 also when no consent is recorded.
  - 5.3 API-26: 204 even when there is no backup.
  - 5.1: backup encryption parameters at R4 (already listed in D1).

---

### D-020 · Admin API (step B11)
- Date: 2026-12-04 · Step: B11 · Decided by: team (B-4), developer (the rest)
- Decision:
  - **Failed sync requests (B-4, option a):** a PUT from the app that reached the backend and was answered with a 4xx or 5xx status, including a refused token. A middleware in front of the user routes counts them after the response is sent. Each failure is one row in a new table, `failed_sync_requests`, holding only its time: no user, path or body (migration 0012). A failure to count is logged at ERROR and never changes the answer. Reads (GET) and admin requests are not counted.
  - **Every admin call is one AdminActivityLog row (SED-9):** views as well as changes. The actions are `view_users`, `suspend_user`, `reactivate_user`, `delete_user`, `view_health`, `view_stats`, `view_security_logs`, `view_activity_log`, `view_defaults` and `change_defaults`.
    - The row is written **before** the action, so nothing happens without an entry. A request refused for its fields (400) or an unknown user (404) is not logged.
    - The entry stays when the user is deleted (there is no foreign key).
  - **What admins see (PRV-1, CON-15):** the API-27 fields plus the user's `id`, which API-28 and API-29 need. The phone number is masked in SQL (`****` + the last 4 digits), so the full number never reaches the admin code. A test fills every user table and checks that no admin response contains any of it.
  - **API-27:** `search` (1–100 characters) matches the name or email address, ignoring case. It is treated as plain text, not a pattern. Users come 50 a page, newest first; `page` runs from 1 to 10 000.
  - **API-28:** returns the user in the API-27 form. An unknown user is 404 `No such user.`
  - **API-29:** deletes the Firebase account first, then the user, whose data goes through `ON DELETE CASCADE`.
    - If Firebase fails, the answer is 500 and the user is kept, so the admin can try again.
    - Firebase "user not found" counts as deleted, so a deletion that stopped halfway can be repeated.
    - Firebase is reached through a new `SignInAccounts` interface.
  - **API-30:** `{ checkedAt, components: [{ name, status }] }` for `api`, `database`, `signaling` and `turn`, each `up` or `down`. The API is up because it answered. The others are checked at the same time, each the way its clients reach it:
    - database: `SELECT 1`;
    - signaling: the Socket.IO handshake on the server's own port;
    - TURN: a TCP connection to the first `TURN_URLS` address.

    A check that fails or takes over 3 s is `down` and logged at WARN.
  - **API-31:** `{ alerts: { sent, successful, failed, retried }, voiceSessions: { connected, failed }, failedSyncRequests }`.
    - An alert is "sent" once it has at least one attempt, and "retried" with more than one.
    - The period applies to when each alert was created, each voice session started and each sync failed.
  - **Periods (API-31 to API-33):** `from` and `to` are optional ISO 8601 UTC times and both are included. `to` before `from` is 400 on `to`.
  - **API-32 and API-33:** newest first, 50 a page. Entries older than 90 days are never shown, even before the B12 cleanup job deletes them.
  - **API-34 and API-35:** reuse the `system-defaults` module and the A5 ranges. API-35 needs all four values. It records the admin and the time on each row, and users who kept the defaults get the new ones.
  - **CORS (A2.5, `cors` 2.8.6):** only on `/admin`, and only for `ADMIN_DASHBOARD_ORIGIN`, a new required setting: one origin, `http` or `https`, with no path.
  - **Errors:** a bad query (`page`, `search`, `from`, `to`) is 400 `VALIDATION_FAILED`, as everywhere else.
- Reason: B-4 option (a) needs no API change. Logging before acting and masking in SQL make SED-9 and PRV-1 hold by construction. Deleting the Firebase account first means a user can never sign in to an account that has no data.
- For B12: the 90-day cleanup also deletes `failed_sync_requests` rows older than 90 days. The 5-minute health check (AVL-1) reuses `HealthService.checkComponents`.
- SRS impact:
  - 5.3 API-27: add `id` to the fields; the search and paging rules; 400.
  - 5.3 API-29: 500 when the Firebase account can't be deleted; repeatable.
  - 5.3 API-30 and API-31: the response formats above; 400 on a bad period for API-31 to API-33.
  - 4.4: the `failed_sync_requests` table.
  - 5.2: `cors` 2.8.6.

### D-021 · Scheduled jobs, API documentation and security review (step B12)
- Date: 2026-12-05 · Step: B12 · Decided by: developer
- Decision:
  - **Scheduler (A2.6, `node-cron` 4.6.0):** runs inside the backend, in UTC, behind a `JobScheduler` interface (`src/integrations/scheduler/`).
    - A run that is still going when the next one is due makes the next one skip.
    - A failed run is logged at ERROR and the job runs again at its next time; it never stops the server.
    - The jobs start once the server is listening and are the first thing stopped on SIGTERM.
  - **Health check (AVL-1):** every 5 minutes (`*/5 * * * *`), reusing `HealthService.checkComponents` (the API-30 checks).
    - Each run writes one INFO line, `Health check finished`, with every component's status. A component's uptime is the checks with it `up` divided by all checks, as AVL-1 measures it.
    - A component that is down is now logged at **ERROR** (SED-17), not WARN as D-020 said. API-30 logs it the same way.
  - **Log retention (SRS 4.4, SED-18):** daily at 03:00 UTC (`0 3 * * *`).
    - Deletes the security log, admin activity log and `failed_sync_requests` rows older than 90 days.
    - Writes one INFO line with how many of each it deleted.
    - It is not an admin action, so it writes no activity log row.
  - **API documentation (A2.3, MNT-3, `@asteasolutions/zod-to-openapi` 9.1.0, which supports zod 4):**
    - Each module has a `<name>.openapi.ts` file describing its endpoints: the API ID, method and path, the request (the same zod schemas `validateRequest` uses), the success status and body, and the error statuses from SRS 5.3. `src/api-operations.ts` lists all 35.
    - Every endpoint documents 400 when it takes input, 401 and 403 when it needs a token, its own errors from 5.3, and 500.
    - The OpenAPI 3.1 document is built at start-up and served at `GET /api/v1/docs` **in development only**. In test and production the path doesn't exist; like any unknown path behind `requireUser`, it answers 401 without a token.
  - **Contract check in the tests (MNT-3):** every JSON answer in the API tests is checked against the document. Errors must have the 5.3 body, the status must be documented, and a success body must match its schema with no extra fields. A test whose answer differs fails. Another test checks that the routes the app serves and the documented ones are the same.
  - **Coverage (MNT-2):** `npm run test:coverage`, which CI now runs, uses `@vitest/coverage-v8` 5.1.2. That is Vitest's own coverage plugin at Vitest's version, so it is treated as part of A2.7. The run fails below 70 % of lines in the services (`src/modules/**/*.service.ts`). At B12: 99 % of service lines, 94 % of the whole backend.
  - **Security review** (`security-reviewer` agent; no critical or high findings):
    - Fixed:
      - **#1 (medium-high).** A user deleted by an admin could re-create their profile with `PUT /me` while their old token was still valid (up to 1 hour).
        - `PUT /me` now updates an existing profile directly.
        - Only when there is none does it ask Firebase whether the account still exists. If it doesn't, the answer is 401 `UNAUTHENTICATED` "This account no longer exists.", the signal for the app to clear its local data (CLAUDE.md §4.11).
        - A first registration works as before, two at once included.
      - **#5 (low-medium).** Signaling checked a peer's rights only when it joined.
        - Every offer, answer and ICE candidate now repeats the join check (owner or voice-authorized contact, emergency not ended).
        - A sender that fails it gets the error (403 or 400) and is taken out of the session. The others are told it left (FR-28, FR-30).
      - **#8 (low).** `requireAdmin` now also needs a verified email address (401 `UNAUTHENTICATED`), as `requireUser` does.
    - Left for D1 (production server):
      - **#2 (medium).** There is no rate limiting: an anonymous flood of PUTs with a bad token writes one security log row and one failed-sync row each.
        - D1 adds Nginx `limit_req` per IP in front of the API and Socket.IO.
        - The stored endpoint is already cut to 200 characters, and the retention job now keeps both tables to 90 days.
      - **#4 (medium).** coturn could relay to internal addresses. The production coturn gets:
        - `--denied-peer-ip` for the private, loopback and link-local ranges (IPv4 and IPv6);
        - `--no-multicast-peers`, `--no-cli`, `--user-quota` and `--total-quota`;
        - the shared secret from an env file, not a command argument.
      - **#6 (low), many sockets or joins from one account, and #7 (low), guessing invite codes:** both are covered by the same rate limiting. Invite codes have 32⁸ ≈ 1.1 × 10¹² values and never expire (A5.10).
    - Not changed:
      - **#3 (medium).** There is no limit on how many records a user can sync, and a user's own lists are not paged. The SRS sets no such limits, so adding them would be a new rule. Left for the team to decide.
      - **#9 (low).** An admin can suspend or delete their own or another admin's account. Accepted: every such action is logged first, and only the `admin:grant` command makes an admin.
      - **#10 (info).** Error details go only to the server log, never into answers. Sound as it is.
    - The reviewer found the SQL, routing, validation, CORS, admin masking, secrets and Docker image sound.
- Reason:
  - Jobs inside the backend need no extra container (A2.6).
  - The document is generated from the same schemas that validate requests, and every test answer is checked against it, so the documentation and the code can't drift apart (MNT-3).
  - Rate limiting and TURN hardening belong in the production Nginx and coturn settings (D1), not in the application code.
- SRS impact:
  - 5.2: `node-cron` 4.6.0, `@asteasolutions/zod-to-openapi` 9.1.0, `@vitest/coverage-v8` 5.1.2.
  - 5.3 API-03: 401 when the account was deleted.
  - 5.3 API-27 to API-35: 401 for an admin whose email address is not verified.
  - AVL-1 and SED-17: uptime from the 5-minute INFO lines; a component down at ERROR.
  - 4.4 and SED-18: the daily deletion at 03:00 UTC, `failed_sync_requests` included.
  - 5.3: the OpenAPI document at `/api/v1/docs` (development only).
  - M5 signaling: signals from a peer who may no longer take part are refused, and the peer is removed from the session.

### D-022 · Flutter project setup (step F1)
- Date: 2026-12-05 · Step: F1 · Decided by: team (B-8, Firebase later), developer (the rest)
- Decision:
  - **App ID and name (B-8):**
    - The Android application ID and iOS bundle ID are both `com.fyp.safetysystem`.
    - The name shown under the icon is **PINGO** (Android `android:label`; iOS `CFBundleDisplayName` and `CFBundleName`).
    - The Dart package is `safetysystem`.
  - **Flutter 3.41.9 (Dart 3.11),** pinned in `pubspec.yaml` (`environment.flutter`) and in CI. *Superseded by D-024: Flutter 3.50.2.*
    - The packages are pinned exactly: `flutter_riverpod` 3.3.2 (A3.1), `go_router` 17.5.0 (A3.2) and `flutter_lints` 6.0.0 (A3.14).
    - These are the latest releases for Dart 3.11. Riverpod 3.5 and go_router 18 need a newer Flutter.
    - The template's `cupertino_icons` was removed, because it is not in A3.
  - **Platforms:**
    - Android: `minSdk` 29, `targetSdk` and `compileSdk` 36 (OE-1, CMP-1). *`compileSdk` 37 from D-029; `minSdk` and `targetSdk` unchanged.*
    - iOS: deployment target 15.0, in the Xcode project and the Podfile (OE-2).
  - **Build settings:** passed with `--dart-define-from-file=env/<name>.json`.
    - `env/dev.example.json` is committed; every other `env/*.json` is git-ignored.
    - The only setting so far is `API_BASE_URL`, the backend's `/api/v1` address. The emulator reaches a backend on the same computer at `10.0.2.2`.
    - `AppConfig.fromEnvironment` checks it at start-up. A missing value, or one that is not a web address, stops the app with a `ConfigException` that names the setting.
    - A release build accepts only `https` (SEC-4).
  - **Structure:**
    - `main.dart` → `bootstrap.dart`, which reads the settings and runs the app in a Riverpod `ProviderScope` with `appConfigProvider` overridden → `app.dart` (`PingoApp`, `MaterialApp.router`).
    - `lib/core/config`, `core/di`, `core/routing` (the `AppRoute` enum of paths, and `routerProvider`).
    - `features/home/presentation`: the Home screen, empty until F10.
    - The theme (F2) and texts (F3) are not there yet, so the app shows no text.
  - **Lint:** `flutter_lints` plus strict casts, inference and raw types, and 27 more rules in `analysis_options.yaml`; package imports only. CI runs `dart format --set-exit-if-changed`, `flutter analyze --fatal-infos` and `flutter test`.
  - **Firebase later (team):** F1 goes on without Firebase core until the team adds the Firebase app files registered for `com.fyp.safetysystem`. F1 stays in progress until then. *Done in D-026.*
- Reason:
  - One ID on both platforms keeps the Firebase registration simple.
  - Pinning Flutter in CI means CI checks the same SDK the team builds with.
  - Checking the settings at start-up makes a wrong build fail at once, not on the first request.
- SRS impact:
  - The app name shown on the phone is PINGO.
  - 5.2: Flutter 3.41.9, `flutter_riverpod` 3.3.2, `go_router` 17.5.0.

### D-023 · Localization scaffold (step F3)
- Date: 2026-12-05 · Step: F3 · Decided by: developer
- Decision:
  - **Where the texts live:** every text the user sees is a message in `lib/core/l10n/arb`. `app_en.arb` is the template and `app_ur.arb` is Urdu.
    - Libraries (A3.12): `flutter_localizations` from the Flutter SDK, and `intl` 0.20.2, the version `flutter_localizations` needs.
    - `flutter pub get` generates `AppLocalizations` into `lib/core/l10n/generated/`. That folder is git-ignored and never edited by hand.
    - Every message needs a description (`required-resource-attributes`), for whoever translates it.
    - Screens use `context.l10n.<message>`.
  - **Both files always have the same messages.** A test fails when the Urdu file lacks one. Until P3 finishes the translations, an Urdu entry may hold a draft.
  - **No text in widget code.** A test reads `lib/app.dart`, every `presentation/` folder and `lib/core/widgets/`, and fails on any string literal there; comments and imports don't count.
    - A text that includes values uses ARB placeholders, never string interpolation, because word order differs in Urdu.
    - The test also checks itself on a sample, so it can't pass by finding nothing.
  - **Which language:** `AppLanguage` holds `en` and `ur`, the codes the backend stores (API-03).
    - Until the user chooses on SCR-30 (P2), the app follows the phone's language when it is English or Urdu, and uses English otherwise.
    - `LanguageController.choose` switches every screen at once.
    - Keeping the choice, and sending it to the backend, come with SCR-30 in P2.
  - **Right to left:** Urdu lays out every screen right to left, through Flutter's own Urdu localizations.
  - **App title:** `appTitle` is "PINGO" in both languages, because it is a brand name.
  - **iOS:** `CFBundleLocalizations` lists `en` and `ur`, so iOS offers Urdu to the app.
  - **Left for F2:** the Urdu font. Phones show Urdu in their default Arabic-script font (Naskh style). A Nastaliq font, if the Figma uses one, comes with the typography in F2.
- Reason:
  - Generating the texts from ARB files is Flutter's standard way (A3.12).
  - Checking both files and the widget code with tests keeps UI-6 true as screens are added, without a custom lint plugin, which would be a new dependency.
  - Following the phone's language is what a new user expects before they choose one.
- SRS impact: UI-6: until the user chooses a language, the app follows the phone's language (English or Urdu), and uses English otherwise.

### D-024 · Encrypted local database (step F4)
- Date: 2026-12-05 · Step: F4 · Decided by: team (Flutter upgrade, new packages), developer (the rest)
- Decision:
  - **Flutter 3.50.2 (Dart 3.14.2)** replaces 3.41.9 (D-022), in `pubspec.yaml` and CI. Every teammate upgrades (`flutter upgrade`).
    - `sqlite3` 3.7.1 (A1.1, the SRS 5.2 version) and `drift_dev` need packages newer than Flutter 3.41.9 allows.
    - Because of the upgrade:
      - `intl` is 0.20.3, the version `flutter_localizations` now needs.
      - Material widgets come from `material_ui` 1.12.0, because `package:flutter/material.dart` is deprecated since Flutter 3.47.
      - The deprecated lint `unnecessary_await_in_return` is removed, leaving 26 extra rules.
      - Generated code is left out of analysis.
      - The Android build moves to Gradle 9.5.0, Android Gradle Plugin 9.3.1 and Kotlin 2.4.20, as in the Flutter 3.50.2 template (Flutter refuses Gradle below 9.3.1). The app module sets its Kotlin JVM target the template's way; the SDK levels stay as in D-022.
  - **Packages,** pinned exactly:
    - drift 2.35.4 (A1.1);
    - sqlite3 3.7.1, built from its SQLCipher source (`hooks: user_defines: sqlite3: source: sqlcipher` in `pubspec.yaml`);
    - flutter_secure_storage 11.2.0 (A3.4);
    - path_provider 2.1.6, for the app's private folder;
    - development only: drift_dev 2.35.3, the latest, and build_runner 2.17.1.
  - **The key (SED-6):**
    - **What it is:** 32 random bytes from `Random.secure`, written as 64 hex digits and given to SQLCipher as a raw key (`PRAGMA key = "x'…'"`).
    - **Where it is kept:** in flutter_secure_storage, which uses the Android Keystore and the iOS Keychain.
      - On iOS it is readable from the first unlock after the phone starts, so background monitoring works while the phone is locked.
      - It never goes into a backup or to another phone (`first_unlock_this_device`).
    - **First run:** a new key is made and stored before the database file is created.
    - **No stored key:** an old file left without its key can never be read, so it is replaced by an empty one.
    - **A stored value that is not a key:** the app stops and keeps the file, instead of deleting the user's data.
    - **Opening:** the app first checks that SQLCipher is present (`PRAGMA cipher_version`), and refuses to open the database rather than store it unencrypted.
  - **Schema (CON-2, SRS 4.4):** the 12 device-side entities, one table each, with snake_case names. The file is `pingo.db` in the app's private support folder.
    - **IDs** are text; the phone makes them (BR-13).
    - **No foreign keys to the user,** because the phone holds only the signed-in user's data.
    - **Cascading deletes:** from an incident to its evidence, shares, alerts and risk events, and from a journey to its locations and risk events. Foreign keys are turned on for every connection.
    - **Indexes:** for the lists and lookups.
    - **One trusted contact per phone number** (FR-52).
    - **One alert per contact per incident,** as on the server (D-017).
    - **Users** keeps no push token, because it stays on the server.
    - **Evidence:** the `text` column is `detailText` in Dart, because drift tables already have a `text()` method.
  - **Stored formats:**
    - Each enumeration value is stored by its Dart name (`lib/core/domain/enums.dart`), so renaming a value needs a migration.
    - Times are stored as ISO 8601 UTC text (`build.yaml`).
  - **Migrations:** the schema is version 1. Every change raises `schemaVersion` and adds its step to `migration`.
  - **Generated code is committed:** `app_database.g.dart` is regenerated with `dart run build_runner build`.
    - CI regenerates it and fails if the committed copy differs.
    - `.gitattributes` marks `*.g.dart` as generated, so pull request diffs fold it.
  - **Start-up:**
    - `bootstrap.dart` opens the database before the app starts, and gives it to the app through `appDatabaseProvider`.
    - It then deletes the location points of every journey that ended more than 30 days ago. The journey itself stays.
  - **Backups:**
    - **Android:** `allowBackup` and `fullBackupContent` are off, and `data_extraction_rules.xml` excludes everything from cloud backup and from transfer to a new phone (Android 12+).
    - **iOS:** a phone backup may hold the database file, but only encrypted, and never its key.
- Reason:
  - The 3.50.2 upgrade is the only way to use the SRS 5.2 sqlite3 version with SQLCipher.
  - **Raw key:**
    - The key is already random, so SQLCipher's slow passphrase derivation adds nothing.
    - Skipping it keeps opening the database fast at start-up and in the background.
  - **Android backup off:**
    - The key never leaves the Keystore, so a database copied to another phone could never be opened.
    - flutter_secure_storage's own data fails to decrypt when restored.
    - The journey trail must never leave the phone (FR-21).
  - **Generated code committed:** unlike the localization code, drift's code is not regenerated by `flutter pub get`, so a teammate who forgot `build_runner` would face confusing errors.
- SRS impact:
  - 5.2: Flutter 3.50.2; add flutter_secure_storage 11.2.0, path_provider 2.1.6, material_ui 1.12.0, intl 0.20.3, and the development tools drift_dev 2.35.3 and build_runner 2.17.1.
  - SED-6: the key is a random 256-bit raw key, made on the first run.

### D-025 · Network layer, connectivity and sync queue (step F5)
- Date: 2026-12-05 · Step: F5 · Decided by: team (refused operations), developer (the rest)
- Decision:
  - **Packages,** pinned exactly: dio 5.11.1 (A3.3), connectivity_plus 7.3.2 (A3.5), uuid 4.6.0 (A3.11).
  - **API client (`lib/core/network`):**
    - `ApiClient.send(ApiRequest)` sends one request, relative to `/api/v1`, to the address in the build settings, and returns the decoded JSON answer.
    - Every request carries `Authorization: Bearer <ID token>` from an `IdTokenSource`. Until sign-in exists (F6), no one is signed in and no token is sent (`TODO(F6)`).
    - The backend counts as unreachable after 10 s without a connection, or 15 s sending or receiving (constants file).
    - **Typed failures:**
      - `ApiError` (status, SRS 5.3 code, message) for an error answer in the 5.3 form.
      - `ApiUnreachable` for no connection, a timeout, a token that can't be read, or an answer that is not the backend's own (a proxy's error page, an unknown code). This is FR-42's "network, but the backend can't be reached".
  - **Connectivity (`lib/core/platform`):**
    - `ConnectivityMonitor` over connectivity_plus. Any network counts as a connection.
    - Whether the backend can actually be reached is learned from the requests themselves (FR-42 error condition).
    - The other half of FR-42, whether cellular service is available for SMS, needs Android code and comes with the SMS fallback in **C3**.
  - **The queue (`lib/core/sync`),** on the F4 `queued_operations` table:
    - **Queueing:** features queue every change for the backend with `SyncQueue.enqueue` (the ID of the record it changes, the type, the priority, the request), online or not.
      - It returns once the change is saved, or throws `QueueSaveFailure` when it can't be saved, for the feature to tell the user (FR-44).
      - **One operation per record:** a newer change to a queued record replaces the queued request and keeps its place (FR-44).
      - The result of a send applies only to the request that was sent, so a change made during a send is sent next and never lost.
    - **Order:** emergency operations first, then the rest in the order they were queued (FR-48), sent one at a time.
    - **When a send fails:**
      - **No connection, a timeout, a server error (500) or an expired sign-in (401):** the operation waits 5 s, then twice as long after each further failure, at most 5 min, with no limit on attempts (A5.8, FR-45). Sending stops there, so the operations after it keep their order (D-015).
      - **A refusal (400, 403, 404, 409): set aside (team, this step).**
        - The operation is kept with status `failed` and logged at WARN with its type and ID only, and the rest of the queue goes on.
        - It is tried again, in its old place, when the connection comes back or the app restarts.
        - A risk event whose journey was refused is refused too ("sync the journey first"), so the two come back together in order.
      - **A `DELETE` answered 404:** done, because the record is already gone (D-016).
    - **When the queue sends:**
      - when an operation is queued;
      - when the connection comes back: everything is due at once and the waits start over (FR-48);
      - when the wait of the operation at the head ends (a timer);
      - at start-up, including any operation whose send the app's stop cut off (REL-2).
      - There is never more than one run at a time, and nothing is sent while the phone is offline (FR-43).
    - **Resending is safe:** every request names its record by the ID the phone made, and the backend's PUTs are idempotent (BR-13, REL-5).
    - **Left for later:** updating a record's own local state once it is synced (for example `Incident.syncStatus`) comes with each feature's sync (F9, J5, C1, I1).
  - **Shared services,** as Riverpod providers:
    - `Clock` (UTC);
    - `AppLogger` (INFO, WARN and ERROR through `dart:developer`, never content);
    - `IdGenerator` (random UUIDs, BR-13).
  - **Start-up:**
    - `bootstrap.dart` builds one `ProviderContainer`, deletes the expired trails, and starts the queue.
    - Sending runs in the background, so opening the app never waits for the network (PER-5).
  - **Android:** the `INTERNET` permission is in the main manifest. Flutter's template has it only in debug builds, so release builds could not reach the backend.
- Reason:
  - **Stopping at a connection failure** keeps the order the backend needs (a journey before its risk events) and avoids a burst of requests that would all fail.
  - **Setting a refusal aside** keeps one operation that can never succeed from blocking the rest, without losing it.
  - **Learning reachability from real requests** needs no extra "ping" traffic and covers the case FR-42 names.
- SRS impact:
  - 5.1 Algorithms: offline queue processing, as above.
  - 5.2: dio 5.11.1, connectivity_plus 7.3.2, uuid 4.6.0.
  - FR-45: an operation the backend refuses is set aside and retried when the connection comes back or the app restarts.
  - FR-42: the cellular service check comes with the SMS fallback (C3).

### D-026 · Firebase core (step F1, completed)
- Date: 2026-12-05 · Step: F1 · Decided by: team (app files, iOS build deferred), developer (the rest)
- Decision:
  - **Package:** firebase_core **5.0.0**, pinned exactly (A1.1).
  - **Firebase app files:** the team registered `com.fyp.safetysystem` on both platforms in the Firebase project and provides the two files.
    - `mobile/android/app/google-services.json` and `mobile/ios/Runner/GoogleService-Info.plist` are **git-ignored and never committed**. Each teammate gets them from the team.
    - CI does not need them: it checks format, lint, generated code and tests, and builds no app.
  - **Android:** the Google services Gradle plugin **4.6.0** (`com.google.gms.google-services`), declared in `settings.gradle.kts` and applied in `app/build.gradle.kts`. It turns `google-services.json` into the settings Firebase reads; it ships no code in the app. Treated as part of the Firebase setup that A1.1 confirms.
  - **iOS:** `GoogleService-Info.plist` is referenced in the Runner target's resources (`project.pbxproj`), so Xcode copies it into the app.
  - **Start-up:** `bootstrap.dart` calls `Firebase.initializeApp()` after reading the build settings and before opening the database. The settings come from the native files, so no Firebase value sits in Dart code or `env/*.json`.
  - **iOS build deferred (team):** the first iOS build on Codemagic is made at the end of **F10**, as the plan allows.
  - **Build note:** Gradle warns that some plugins don't yet support Android's built-in Kotlin. It is informational: D-024 keeps `android.builtInKotlin=false`, and the APK builds.
- Checked: the debug APK builds; on the Android 16 emulator Firebase reports "initialization successful" and the first screen shows in 5.4 s, with no errors.
- Reason:
  - The native files are how Firebase expects each app to be configured, and they keep project IDs and API keys out of the code.
  - Keeping them out of git follows CLAUDE.md §5 (they come from the team).
- SRS impact:
  - 5.2: firebase_core 5.0.0 (unchanged from SRS 5.2).
  - None otherwise; the iOS deferral is a development note (CLAUDE.md §7).

### D-027 · Design system from Figma (step F2)
- Date: 2026-12-05 · Step: F2 · Decided by: team (icons, font, status colours, field errors), developer (the rest)
- Decision:
  - **Source:** the team's final Figma file, sections A–I (screens 384 wide). It has no Figma components or variables, so the tokens were read from the screens themselves.
  - **Icons (team):** `flutter_tabler_icons` **1.43.0**, pinned exactly; the Figma uses Tabler icons.
  - **Font (team):** the phone's own (Roboto on Android, San Francisco on iOS). No font file is bundled and no style names a font family; the Figma's Roboto is Android's own.
  - **Tokens (`lib/core/theme/`):**
    - `AppColors`: white base, jet black `#111111` accent, the greys of the Figma, red `#DC2626` for emergency actions and green `#15803D` for "I'm safe".
    - `AppTextStyles`: 21 styles (header title, heading, intro, rows, fields, buttons, chips, notes, navigation, avatars), sizes and weights from the Figma.
    - `AppSpacing`, `AppRadii`, `AppSizes`, `AppMotion`.
    - `buildAppTheme()` gives Material widgets the same colours and is set in `app.dart`.
    - Widget code may not name a colour or a font size directly; a test checks it.
  - **Status colours (team):** follow the Figma. A status that is fine (Active, Online, Delivered, Connected) is a green chip with a check, and the emergency header has a red dot. The SRS 4.5 rule ("red only for emergency actions, green only for I'm safe") is read as covering **buttons and actions**; no other button or control is red or green. The SRS wording is corrected in Section D2 (item 14).
  - **Chip green (developer, UI-7):** the Figma's green text on the light green chip is 4.47:1, just under the 4.5:1 small text needs. Chip text and icons use `#157C3D`, the same green darkened just enough (4.70:1). The team may revert this.
  - **Field errors (team):** the Figma shows no error or focus state, and red is reserved. A field with an error gets a 2 px black border and, below it, the message in black after an alert icon; screen readers announce it. A focused field has a 1 px black border.
  - **Shared widgets (`lib/core/widgets/`):**
    - `AppButton`: primary (black), outline, emergency (red), safe (green); regular (full width) or small; grey when it can't be used yet.
    - `AppTextField`: label above, icon, helper or error message, a show/hide eye for passwords.
    - `StatusChip`: icon, text and colour (green or grey).
    - `AppHeader`: black, with the title and an optional back arrow.
    - `AppNavigationBar`: the five tabs (Home, Journey, Contacts, Incidents, Settings), the shown tab on a pill.
    - `AppCard`, `AppListCard`, `AppListRow` (title, subtitle, leading, trailing, optional tap), `RowChevron`.
    - `AppSwitch` (46 × 26) and `AppRadio` (24): drawn to the Figma's sizes, because Material's switch and radio have other sizes and shapes.
    - `IconTile` (three sizes), `InitialsAvatar` (three sizes; `initialsOf` in `lib/core/formatting/`).
    - `NoteBanner`, `OfflineBanner`.
    - `AppDialog` with `showAppDialog` (icon tile, title, message, side-by-side actions).
  - **Accessibility and size (UI-3, UI-7):**
    - Heights are minimums, so controls grow with the phone's text size instead of clipping.
    - Every control has a touch area of at least 48 × 48, and every control and status has a screen-reader label (checked with Flutter's tap-target, label and contrast guidelines).
    - Arrows and chevrons flip when the app is in Urdu (UI-6).
  - **Texts:** the tab names and the password eye's labels are in both ARB files. The Urdu wording is the developer's and is reviewed in **P3**.
  - **Widget gallery:** `lib/dev/`, route `/dev/widgets`, registered only in debug builds (`kDebugMode`), so it is never in a release. It shows every token and widget with sample texts from the Figma. Those samples are a developer tool, kept in English and not translated.
- Checked: on the Android 16 emulator the gallery shows every widget matching the Figma (colours, sizes, chips, header, navigation, dialog); 132 tests pass.
- Reason:
  - One set of tokens and widgets keeps all 30 screens consistent and makes a later colour or size change a one-line edit.
  - Following the Figma's status colours keeps the app as the team designed it, while red and green buttons still mean only emergency and "I'm safe".
- SRS impact:
  - 5.2: add flutter_tabler_icons 1.43.0.
  - 4.5: correct the red/green sentence (D2 item 14).
  - 5.4: the screenshots of the built app (Q2) will show the green status chips.

### D-028 · Account screens and sign-in (step F6)
- Date: 2026-12-05 · Step: F6 · Decided by: developer
- Decision:
  - **Package:** firebase_auth **7.0.0**, pinned exactly (A1.1). The app reaches it only through `AuthService` (`lib/features/account/domain/`), which is also the `IdTokenSource` that adds the ID token to API calls. `SignedOutIdTokenSource` is removed.
  - **Account stages:** signed out, email not verified, profile missing, signed in.
    - Each route belongs to one stage. When the stage changes, the router sends the user to that stage's first screen, so a screen of another stage is never shown (SEC-1).
    - The widget gallery is open at every stage (debug builds only, D-027).
  - **Staying signed in (FR-53):** at start-up the stage comes from Firebase's kept sign-in and the Users row in the encrypted database, with no network call. If Firebase signs the user out by itself, the app returns to Welcome.
  - **Sign in:**
    - Unverified email → Verify your email (UC-01 E2).
    - Verified → `GET /me` (API-02). With no profile yet → Profile. With a profile → it is saved in the encrypted database (Users, and Consent once there is one) → Home.
    - If `GET /me` fails, the user is signed out again and told why (E3). The app is never half signed in.
  - **Verify your email (SRS 5.4):**
    - "I've verified my email" reloads the account. Once it is verified, the app refreshes the ID token, because the backend refuses a token that still says "not verified" (D-012), then continues.
    - "Resend link" sends the link again and says so.
    - The Figma copy is kept.
  - **Profile (SCR-06):**
    - Full name (at most 100 characters, D-013).
    - The email, read-only, from the account.
    - The phone number in international format: spaces, dashes, brackets and dots are removed, and it is sent as E.164.
    - The language is the one the app is showing.
    - "Save and continue" sends `PUT /me` (API-03) with the platform and app version, then reads `GET /me`.
  - **Direct calls:** `GET /me` and `PUT /me` happen while the user waits on the screen, so they go straight to the backend rather than through the offline queue (D-025), and a failure shows on that screen.
  - **App version:** the Flutter tool sets `FLUTTER_BUILD_NAME` and `FLUTTER_BUILD_NUMBER` from `pubspec.yaml`. `AppConfig` reads both, and the app fails fast without them, so no extra package is needed. The platform comes from `defaultTargetPlatform`.
  - **FCM token:** sent as null until F8 (`TODO(F8)`).
  - **Messages (FR-53):**
    - Every Firebase code meaning "this email and password don't match an account" gives one message that doesn't say which field was wrong (E1).
    - No internet: connect and try again (E3).
    - A suspended account (Firebase `user-disabled`, or the backend's 403) has its own message.
    - Reset password never says whether an account uses the address: Firebase's `user-not-found` is ignored.
    - Field problems show under the field. Failures from Firebase or the backend show under the form, in black with an alert icon (D-027), and screen readers announce them.
    - Sending the form again clears the last failure.
    - A new password needs at least 6 characters (Firebase's minimum). Sign in only checks that a password was typed.
  - **Back arrows:**
    - Sign up goes back to Welcome, and Reset password to Sign in.
    - On Verify your email and Profile, the arrow signs out and returns to Welcome, for example to use another email. These first-run screens have nothing behind them.
    - Sign in has no back arrow, as in the Figma.
  - **Left for later steps:**
    - `TODO(F7)`: onboarding comes before Home after the first sign-in.
    - `TODO(P2)`: on a 401 "This account no longer exists" (D-021), sign out and clear the local data (CLAUDE.md §4.11). Opening Profile from Settings also comes in P2.
  - **Shared widgets and tokens:**
    - New widgets: `ScreenBody` (content with the buttons at the bottom, scrolling together when they don't fit), `ScreenHeading`, `PromptLink`, `EmphasisText` and `InlineError`.
    - Additions to existing widgets: `IconTileSize.hero`; `AvatarSize.profile`, which shows a person icon until a name is typed; `NoteBanner(announce:)`; `AppTextField(readOnly:, onSubmitted:)`.
    - New spacing, size and text-style tokens from the Figma.
    - The gallery shows them all.
  - **Texts:** 47 new messages in both ARB files. The Urdu wording is the developer's and is reviewed in **P3**.
- Checked:
  - Setup: the Android 16 emulator, the local backend and the team's dev Firebase project, with a test account `pingo.f6.check@example.com`.
  - Sign up and verify: Firebase sent the verification email, and "I've verified my email" was refused at first. The account was then marked verified with the admin SDK, since `example.com` receives no mail.
  - Profile: the backend's row has platform `android`, app version `0.1.0+1`, the phone in E.164, language `en` and no FCM token. The first save landed during a backend restart and showed the no-connection message, as it should.
  - Offline restart: in airplane mode the app opened on Home.
  - Signing in again, after clearing the app's data: a wrong password and an unknown email gave the same message, and the right details reached Home.
  - Cleanup: the test account was then deleted from Firebase and the database.
  - Tests: 209 pass; 11 of 11 mutations caught.
- Reason:
  - One stage that the router follows keeps the rules for who sees which screen in one place, where they can be tested.
  - Restoring the stage from the phone keeps the app usable offline (FR-53), which SOS and journeys need.
  - Signing out after a failed `GET /me` keeps the stage machine simple and the user's next step clear.
- SRS impact:
  - 5.2: firebase_auth 7.0.0 (unchanged from SRS 5.2).
  - None otherwise.

### D-029 · Mandatory onboarding and App blocked (step F7)
- Date: 2026-12-06 · Step: F7 · Decided by: team (onboarding per phone, items per phone) and developer
- Decision:
  - **Package:** permission_handler **13.0.2**, pinned exactly (A3.7). Its Android part (14.1.1) compiles against Android API 37, and Gradle refuses an app compiled against less, so the app's `compileSdk` is now **37** (D-022). `targetSdk` stays 36 and `minSdk` 29, so the phones supported (Android 10–16) and the app's behaviour on them are unchanged; only the API list the code is checked against is newer.
  - **The items (FR-50, BR-16):** location "Allow all the time", contacts, SMS, notifications, microphone, battery optimization off, and "Pause app activity if unused" off, in that order.
    - **Only the items the phone has (team):** an iPhone shows four (no SMS, battery optimization or "Pause app activity if unused", CLAUDE.md §7), and Android 10 shows six (the setting came with Android 11). The counter counts the items shown.
    - **Location** is one item: the app asks for "while in use" first, then "all the time"; from Android 11 the phone answers the second by opening its settings, and the app checks again on return (FR-50 error condition).
    - **Battery optimization** is covered by permission_handler (`ignoreBatteryOptimizations`), so the Kotlin code is needed for one setting only, not the two A3.7 allowed: "Pause app activity if unused", read with `PackageManager.isAutoRevokeWhitelisted` and opened with `ACTION_AUTO_REVOKE_PERMISSIONS` (on Android 16 this opens the app's page, with the switch under "Unused app settings") (`UnusedAppSettingChannel.kt`, no new Android library). The Dart side reaches it only through `PhoneAccess` in `lib/core/platform/`.
    - iOS limited contacts access counts as allowed: the user can still pick trusted contacts from it.
  - **Onboarding is per phone (team):** the Consent row on the phone records that onboarding was finished on this phone. Signing in copies only the backup choice from the backend, so a new phone goes through "Before you start" again, and the same phone does not.
  - **Continue (SCR-07):** enabled only when every item shown is done; it checks the phone again first. It queues `PUT /me/consent` (API-05) with the time and the backup choice already held, then records the confirmation on the phone. Queued first, so if the app stops in between the user only confirms again (BR-13). A phone with no room left says so (FR-44).
  - **Refusals (FR-55, UC-14 E2, USE-6):**
    - A refused item shows, under its card, what stops working without it and that tapping its button again opens the phone's settings.
    - The second tap opens the settings, as does the first when the phone no longer shows its prompt (permission_handler reports this only on a request; Android 10–12 also show no prompt for notifications that were turned off).
    - The message goes once the item is done.
  - **App blocked (SCR-08, FR-55, UC-14 E1):** after onboarding, any item that is off blocks the app. The screen names the first missing item with its own heading, says why the app needs it, and "Open phone settings" opens the app's page there, which also holds the "Pause app activity if unused" switch (reached through the Kotlin code). Turning a permission off in Android's settings restarts the app, so the check at start-up catches it; a setting does not, so the check on return catches it.
  - **When the app checks:** at start-up (`bootstrap.dart` waits for it), at sign-in, each time the user comes back to the app, and after any change to the emergencies or journeys on the phone. An emergency not ended yet, or an active journey, puts the block off until it ends (FR-55); onboarding is not put off.
  - **Routing:** one `AppStage` joins the account stage (D-028) with the check: signed out, email not verified, profile missing, checking, onboarding, blocked, ready. While the first check runs (`checking`), the user stays on the screen they are on.
  - **Manifest and iOS:**
    - Android declares the location (fine, coarse, background), contacts, SMS, notification, microphone and battery-optimization permissions.
    - iOS has the location, contacts and microphone usage texts in `Info.plist` (English; Urdu with the rest in P3), and the Podfile compiles in permission_handler's location, contacts, notifications and microphone parts only.
  - **Shared widgets and tokens:**
    - `StatusMark` (a white check on green when done, a white cross on grey when off).
    - `AppCard(radius:)` and `ScreenBody(contentTopPadding:)`.
    - Tokens from the Figma: the 16 px card corners, the 54 px card height, the mark's sizes and grey, and the card and counter text styles.
    - The gallery shows the mark.
  - **Texts:** 45 new messages in both ARB files. The Urdu wording is the developer's and is reviewed in **P3**.
- Checked:
  - 273 tests pass (onboarding service, store, consent sync, access check and controller, the plugin over its channels, routing, both screens, the full account-to-onboarding flow); `flutter analyze` has no issues. 17 of 17 mutations caught.
  - On the Android 16 emulator, with a test account (deleted afterwards from Firebase and the database):
    - After the profile, SCR-07 showed the seven items as in the Figma. Location asked "while in use", then opened the phone's location page for "Allow all the time". Contacts refused once showed its message, and the second Allow opened the app's settings. The battery prompt and the "Pause app activity if unused" switch (named "Manage app if unused" on Android 16) both worked; 7 of 7 enabled Continue, which led to Home.
    - The backend's consent row had the confirmation time, with backup off.
    - Microphone turned off in settings: Android restarted the app, which opened on SCR-08 "Microphone access is off"; turned back on from "Open phone settings", the app went to Home on return without a restart.
    - Battery optimization turned back on, and later "Manage app if unused": SCR-08 on return, Home once fixed. On Android 16 only "Unrestricted" turns battery optimization off; "Optimized" keeps the block.
    - A cold start after onboarding went straight to Home.
- Reason:
  - Asking only for what the phone has keeps the counter honest and never blocks an iPhone on a setting it doesn't have.
  - Opening the phone's settings on the second tap always gives the user a way forward, even where the phone shows no prompt.
  - Checking at start-up and on every return catches each way an item can be turned off, without a background service.
- SRS impact:
  - 5.2: permission_handler 13.0.2.
  - D-section: SCR-07 per platform (iPhone four items, Android 10 six); onboarding repeated on a new phone.
  - D-section: Android words the switch the SRS calls "Pause app activity if unused" differently by version ("Manage app if unused" on Android 16, seen on the emulator); the app keeps the SRS name, and the SRS could say "or the phone's equivalent".

### D-030 · Push notifications (step F8)
- Date: 2026-12-06 · Step: F8 · Decided by: developer; the team chose to build and check on the emulator now and on two real phones later
- Decision:
  - **Packages:** firebase_messaging **17.0.0** (A1.1) and flutter_local_notifications **23.0.4** (A3.10), pinned exactly. flutter_local_notifications needs Android core-library desugaring, so the Android build adds `desugar_jdk_libs` **2.1.4**, as the plugin's setup guide requires. It is a build library, not a Dart dependency.
  - **The push ID is the Firebase installation ID (FID):**
    - firebase_messaging 17 deprecates `getToken` and `onTokenRefresh` in favour of `register()` and `onRegistered`, which gives the FID. firebase-admin 14.5 deprecates token messages in favour of `fid:`.
    - The app sends the FID in API-03's `fcmToken` field. The field name and the API contract are unchanged. The backend sends with `fid:`. This settles the D-016 note on FCM targeting.
    - Firebase refuses `register()` unless the app turns it on: `firebase_messaging_installation_id_enabled` in the Android manifest, and `FirebaseMessagingInstallationIdEnabled` in the iOS `Info.plist`. The emulator check found this, and a test now guards both.
    - With Google Play services older than 26.12, Firebase registers through its older path and still gives the FID. The emulator (26.05) took that path and received pushes sent to the FID. Phones with 26.12 or newer take the new path, which the real-phone check covers.
  - **When the phone registers (SI-2):**
    - at start-up when a user is signed in;
    - at each sign-in;
    - each time Firebase gives a new ID while the user is signed in.
    - Each ID goes through the queue (FR-44) as `PUT /me`, with the profile kept on the phone and the phone's details. There is one operation per user (`profile:<uid>`), so a newer one replaces one still waiting.
    - The profile screen (SCR-06) sends no ID; the registration that follows sends it.
    - Signing out unregisters the phone, so a phone that no one is signed in on gets no alerts.
  - **One phone, one user (backend):**
    - When a user registers or updates with a push ID saved for another user, it is cleared from that user in the same SQL statement. After a second person signs in on a phone, alerts for the first no longer reach it.
    - A deleted account takes nothing. Sending the same ID again keeps it (BR-13).
  - **Showing pushes (FR-22, CI-4):**
    - Pushes are data messages (D-016), so the app shows each notification itself, in all three states. On screen it uses `onMessage`. In the background and when closed it uses the background handler, which builds what it needs without the app's screens.
    - Texts are in the phone's language (UI-6); following the language chosen in the app comes in P2.
    - There is one Android channel, "Emergency alerts", at the highest importance. Its icon is a white shield (Tabler shield-check, MIT) in `res/drawable`, kept in release builds by `res/raw/keep.xml`.
    - There is one notification per emergency: its ID comes from the incident ID (FNV-1a, 31 bits), so "is safe" replaces "needs help". A push the app doesn't understand is logged and not shown.
  - **Left for later steps:**
    - Tapping a notification opens the app. Opening the contact's emergency screen (SCR-20) comes with that screen in C2 (`TODO(C2)`).
    - The R8 rules for release builds come at D4 (`TODO(D4)`).
    - iOS has the `UNUserNotificationCenter` delegate, the `remote-notification` background mode and the FID setting. iOS pushes still need the APNs key (D4).
  - **Texts:** 6 new messages in both ARB files. The Urdu wording is reviewed in P3.
  - **Backend tidy-up:** removed a stray doc comment above `updateProfile` and merged its useful line into that method's comment.
- Checked:
  - Tests and analysis:
    - 308 mobile tests pass, and `flutter analyze` reports no issues.
    - 668 backend tests pass; lint is clean.
    - Mutations:
      - Mobile: 12 of 12 caught, plus the manifest flag.
      - Backend: 3 of 5 caught. The other 2 are equivalent: PostgreSQL runs a data-changing `WITH` step that nothing reads after the main statement, so the user's own row is already updated. The `id <>` guard stays, because the PostgreSQL documentation doesn't promise that order.
  - On the Android 16 emulator (Google Play services 26.05), with two test accounts, deleted afterwards from Firebase and the database. The contact signed in on the emulator. The other account was driven through the backend API: invite, accept, incident, API-18 alerts, end.
    - The backend stored the phone's installation ID at sign-in. After it was cleared in the database, the app stored it again at the next start.
    - Each alert answered `successful` and showed "Test Owner needs help" on the emulator:
      - on screen;
      - in the background (after Home);
      - after the app's process was killed; the background handler started its own engine.
    - Ending the third emergency replaced its notification with "Test Owner is safe". Each emergency had its own notification, and the IDs matched an independent FNV-1a calculation.
  - **Not yet checked:**
    - The step's done condition: a real Android phone in all three states (the team chose to check later).
    - Unregistering on sign-out on a phone. It is unit-tested, but there is no sign-out button after Home until P2.
    - The new FID path on Google Play services 26.12+.
- Reason:
  - Following the libraries' current API on both ends avoids building on deprecated calls, and the API contract stays as it is.
  - Registering at start-up and sign-in, through the queue, keeps the backend pointing at the right phone even after an offline sign-in, and re-sending is harmless (BR-13).
  - Moving the ID to the latest user stops alerts meant for one person from reaching another person's phone.
  - One notification per emergency keeps the contact's list short and always shows the latest state.
- SRS impact:
  - 5.2: firebase_messaging 17.0.0 (as in SRS 5.2) and flutter_local_notifications 23.0.4 (add).
  - SI-2: "registers its device token after sign-in" becomes "registers the phone's Firebase installation ID at sign-in and at each start".
  - 5.3 API-03: `fcmToken` holds the Firebase installation ID (name unchanged).
  - D-section: a push ID belongs to the last user who signed in on that phone; one notification per emergency, replaced when the person is safe.

### D-031 · Trusted contacts (step F9)
- Date: 2026-12-07 · Step: F9 · Decided by: the team (invite flow, SMS, phone numbers, new-contact defaults, checking on emulators first); developer (the rest)
- Decision:
  - **Packages:**
    - flutter_contacts **2.6.4** (A3.9) to pick a phone contact.
    - phone_numbers_parser **9.2.4** (A3.15) for international numbers.
    - Both pinned exactly. Sending SMS needs no package (A3.16).
  - **Invite flow (team):**
    - The invited person types the 8-character code from the SMS on SCR-19 (Invitations).
    - The app first shows whose invite it is ("Sara Owner wants you as a trusted contact"), then Accept (API-09).
    - The code is read without spaces and in capitals, so it can be typed as it looks.
  - **API-36 `POST /invites/preview` (new):**
    - Answers the inviter's name for a code.
    - It refuses a code as API-09 would: own invite 400, unknown or removed 404, used by someone else 409. The person who already accepted may look again.
    - The team was told a GET. It became a POST with the code in the body, as API-09 has it, so the code never sits in a URL, where server and proxy logs keep it.
  - **Sending the SMS (team, A3.16):**
    - Android uses Kotlin `SmsManager` behind `SmsSender` in `lib/core/platform/`:
      - long texts are split into parts;
      - each part reports back through a one-time, app-only receiver;
      - the app gets "sent" only when every part has gone.
    - iOS opens the system message composer, pre-filled (CLAUDE.md §7). It answers sent, cancelled or failed; a phone that can't text answers failed.
    - The invite text is in the inviter's language (CLAUDE.md §4.16). It names the inviter, says to install PINGO, sign in, open Contacts → Invitations, and holds the code.
  - **Adding a contact (SCR-17, UC-13):**
    - The user picks a phone contact; one row for each number the contact has.
    - The number becomes E.164 using the country of the user's own number (team), so 0301 2345678 from a Pakistani user becomes +923012345678.
    - Numbers are checked by length for their country only, so test numbers such as the emulator's +1 555 numbers pass.
    - The app refuses a contact with no usable number, the user's own number, or someone already added.
    - The name is the phone's name, trimmed and cut to 100 characters, or the number when the name is empty.
    - **New contacts (team):** SOS alerts on, SOS voice off.
  - **Sending order:**
    - The app adds the contact on the backend directly (API-07), which answers the invite code. Then it sends the SMS.
    - The contact is kept as "not sent" with its code before the SMS goes. It turns "Pending" only after the phone reports the SMS sent, so a stop in between never shows an invite as sent.
    - **Offline (UC-13 4a):** the contact is kept as "not sent" and its API-07 request is queued. Resend gets the code once online.
    - **Resend** sends the kept code again, which works offline, and gets a code first when there is none.
    - A cancelled or failed SMS leaves the contact "not sent" with Resend.
  - **Changing and removing (SCR-18):**
    - The two switches and Remove go through the queue (API-07 and API-08), and are queued before the phone's copy changes.
    - Remove asks first.
    - A removal the backend no longer has (404) counts as done (D-016).
  - **Refreshing (SCR-16):**
    - On opening, the app reads the backend's list (API-06).
    - The backend can only make a contact Active; the phone then drops the kept code. The phone's own switches stay as they are.
    - Contacts only the backend has, such as after a reinstall, are added, unless their removal is still waiting in the queue.
    - Offline, the list stays as the phone has it.
  - **Screens:**
    - SCR-16 to SCR-19 follow the Figma.
    - SCR-16's "Invitations for you" link has no count: invites arrive by SMS, so the phone can't know how many are open.
    - A pending row keeps Resend at a 48-point touch area, so it is taller than the Figma row. Screen readers offer Resend as an action of the row.
    - Until F10 adds the Contacts tab, the screens open by route (`--route /contacts` or `/invitations`; `TODO(F10)`).
  - **Texts:** 50 new messages in both ARB files, including the SMS. The Urdu wording is reviewed in P3.
- Checked:
  - Tests and analysis:
    - 404 mobile tests pass; `flutter analyze` and `dart format` report nothing.
    - 678 backend tests pass; lint is clean.
    - Mobile mutations: 15 of 15 caught (refresh rules, own number, duplicates, cancelled SMS, queue order, kept code, code capitals, name limit, store owner filter, error mapping).
  - On two Android 16 emulators, with two test accounts, deleted afterwards from Firebase and the database:
    - A added B from the phone's contacts. Android's SMS sender reported the invite sent, and A's sent box held it to +15555215556 with the right text and code. A showed B as Pending.
    - The emulators did not pass the message between them. Their documented way addresses another emulator by its console port (5556), and the app always sends the full international number, as a real phone needs. So the same text was delivered to B through B's emulator console, from A's number.
    - B signed in, typed the code in small letters, saw "Sara Owner wants you as a trusted contact" (API-36) and accepted.
    - A reopened Trusted contacts and saw B as **Active**, "Alerts on · Voice off".
    - Turning SOS voice on reached the backend through the queue. Removing B, after the confirm, left the backend list empty.
  - **Not yet checked (team, with the F8 check):** a real SMS between two real Android phones, and the iOS composer (first iOS build at F10).
- Reason:
  - Typing the code means the app never needs to read the user's SMS. Seeing the inviter first means nobody agrees to help a stranger by mistake (BR-18).
  - Platform code for SMS avoids a thinly maintained plugin and reports whether the SMS really went.
  - Saving as "not sent" until the phone confirms keeps what the user sees true, and Resend covers every failure.
- SRS impact:
  - 5.2: add flutter_contacts 2.6.4 and phone_numbers_parser 9.2.4; SMS sending is platform code (no package).
  - 5.3: add API-36 `POST /invites/preview` (body `inviteCode`; answers `ownerName`; 400, 404, 409 as API-09).
  - UC-13 step 6 and SCR-19: the invited person types the code from the SMS and sees whose invite it is before accepting.
  - SCR-16: the invitations link has no count.

### D-032 · Home shell (step F10)
- Date: 2026-12-07 · Step: F10 · Decided by: the team (build Home now, the first iOS build when the Codemagic account is ready); developer (the rest)
- Decision:
  - **Shell:**
    - The five main screens (Home, Journey, Trusted contacts, Incidents, Settings) sit in one go_router `ShellRoute` under the bottom navigation. Switching tabs shows the screen at once, without a slide.
    - Screens opened from a main screen stay outside the shell, so they cover the navigation and show a back arrow (SRS 4.5).
    - A tab is rebuilt each time it opens (no kept state per tab), so SCR-16 reads the backend's list again, as D-031 needs.
    - The phone's back button on another tab returns to Home; on Home it leaves the app. This follows Android's rule for bottom navigation and keeps a back press from closing a safety app by accident.
  - **Tabs not built yet:** Journey (J1), Incidents (I1) and Settings (P2) show their header and "Coming soon", with a `TODO(<step>)` in the router. The Contacts tab opens SCR-16; the three `TODO(F10)`s are resolved.
  - **SCR-09 Home (Figma):**
    - The greeting says Good morning (5:00–11:59), Good afternoon (12:00–16:59) or Good evening, by the phone's clock. The hours are in `AppConstants`.
    - The name is the full name from the profile kept on the phone, so Home works offline. The Figma shows the first name only; the app doesn't split names, as a first word isn't always the name people use (for example "Muhammad Ali").
    - **Connection chip (FR-49):** Online (green, wifi icon) or Offline (grey, wifi crossed out). It follows the phone's connection as it changes. If the connection can't be read, it says Unknown (FR-49 error condition). The other FR-49 statuses (SMS service, location, battery, queue) come with P1.
    - **SOS button:** the Figma's red 176-point button in a pale red ring, with "Hold 2 sec". It does nothing until E1 wires the 2-second hold (`TODO(E1)`). A screen reader reads it as one item.
    - **Journey card:** "No active journey" with Start journey, which opens the Journey tab. Showing a journey in progress comes with J5 (`TODO(J5)`).
    - The offline banner of SRS 4.5 is for the monitoring screens (J5), not Home.
  - **Texts:** 14 new messages in both ARB files. The Urdu wording is reviewed in P3.
  - **First iOS build (D-026):** not run yet. It waits for the team's Codemagic account and `GoogleService-Info.plist`, so F10 stays open until it passes.
- Checked:
  - Tests and analysis:
    - 431 mobile tests pass; `flutter analyze` and `dart format` report nothing.
    - Mutations: 14 of 14 caught (greeting hours, chip states, Unknown on error, live connection changes, selected tab, tab mapping, Start journey, back to Home, name lookup and its user filter, the phone's clock).
  - On the Android 16 emulator, with a test account deleted afterwards from Firebase and the database:
    - After sign-up, profile and SCR-07, Home matched the Figma ("Good evening", the name, Online, SOS, the hint, the journey card).
    - Each tab opened its screen with its tab selected. Contacts opened SCR-16; Add contact covered the navigation, and back returned to it.
    - The phone's back button on Incidents returned to Home, and on Home it left the app.
    - Airplane mode turned the chip to Offline at once, and back to Online when it was turned off.
- Reason:
  - One shell keeps the navigation in one place, and each later step only replaces its tab's screen.
  - Reading the name and connection on the phone keeps Home working offline, where the SOS button must always be.
- SRS impact:
  - SCR-09: the greeting uses the full name; the chip can also say Unknown (FR-49).
  - 4.5: back on a main screen other than Home returns to Home.

### D-033 · Manual SOS and the emergency state (step E1)
- Date: 2026-12-07 · Step: E1 · Decided by: developer
- Decision:
  - **Package:** geolocator **14.0.1** (A3.6), pinned exactly. Later 14.x versions need a newer `dbus` than connectivity_plus 7.3.2 allows. Going back on connectivity_plus would lose its iOS fix, so geolocator stays on 14.0.1 until both agree.
  - **SOS button (FR-1, CLAUDE.md §4.3):**
    - Pressing and holding fills a red ring around the button. When it is full, after 2 seconds (`AppConstants.sosHoldDuration`), the emergency starts.
    - Letting go early, or sliding the finger off, empties the ring and starts nothing.
    - With a screen reader, the button's long-press action starts the emergency at once, as a held finger can't be timed there. Its hint says "start an emergency".
  - **Starting (BR-1, FR-36, FR-37, PER-1):**
    - SOS goes straight to the emergency, with no safety check. While one is going on, another press starts no other.
    - Only these steps happen before the user is in the emergency:
      1. The incident (trigger `manual`, start time in UTC) is saved on the phone.
      2. Its `PUT /incidents/{id}` (API-12) is queued first in the sync queue (emergency priority).
      3. The state becomes Emergency active.
    - Two steps follow at the same time, and neither can delay or end the emergency (BR-14); a failure in either is logged.
      - The hand-over to M4 through `EmergencyCommunicator`. Until C1, nothing is sent (`TODO(C1)`).
      - The start location, with a 10-second limit (`AppConstants.startLocationTimeLimit`). It is saved as location evidence and queued as API-13. If the phone gives no location within the limit, the evidence says the location is unavailable (FR-36). Recording the location throughout the emergency comes with C5 (`TODO(C5)`).
    - If the phone can't save the incident (for example, storage is full), the emergency still starts. SCR-13 then shows a note that it couldn't be saved on the phone (FR-37).
    - The incident's sync status stays `pending` on the phone until I1 shows it (`TODO(I1)`).
  - **Emergency state:**
    - The app has two states so far: no emergency, and Emergency active. Safety check pending comes with E3 and Ended with E2 (Figure 4.8).
    - The emergency is read from the phone at start-up, so one going on is the first screen after a restart (REL-2). It is the user's own: signing out clears it from the screen.
  - **Routes:** a new `emergency` stage comes first once the user is signed in, before onboarding or a blocked phone, so nothing can hide an emergency. SCR-13 has no back arrow and no navigation bar.
  - **SCR-13 so far:** the header "Emergency active", the start time in the phone's 12- or 24-hour format, and the connection chip. The location card, alert status, "I'm safe" and the no-contacts note come with E2 (`TODO(E2)`).
  - **Texts:** 4 new messages in both ARB files. The Urdu wording is reviewed in P3.
- Checked:
  - Tests and analysis:
    - 475 mobile tests pass; `flutter analyze` and `dart format` report nothing.
    - Timed tests:
      - PER-1: 20 starts, each in the Emergency active state in under 2 s after the hold, while the location and alerts never answer.
      - REL-1: 100 starts, every one saved and queued.
    - Mutations: 18 of 18 caught. They covered:
      - the button: early release, sliding off, the screen reader action;
      - starting: a second press, an emergency already going on, a failed save and its note on SCR-13;
      - the follow-up: the hand-over to M4, the start-location limit and its time, a failure kept from the emergency;
      - the queue: emergency priority, the trigger's wire name;
      - the phone: only an emergency not ended, newest first, read again after a restart;
      - routes: the emergency stage before onboarding, and its screen.
  - On the Android 16 emulator, with a test account deleted afterwards from Firebase and the database:
    - A tap and a 1-second hold started nothing. A held press filled the ring, and after 2 seconds SCR-13 showed "Started 8:58 PM" and Online.
    - The incident reached the backend with trigger `manual`.
    - **Location Accuracy dialog:** Google's "Location Accuracy" dialog then opened over SCR-13. Geolocator shows it when the phone's location settings don't allow the best accuracy (this emulator had Location Accuracy off). Nobody answered it in time, so 10 seconds after the start the evidence said the location was unavailable, as FR-36 says. "No thanks" closed it and SCR-13 stayed. On phones with Location Accuracy on, it doesn't open.
    - After the app was stopped and opened again, SCR-13 was the first screen.
    - **Offline:** after the app data was cleared and the user signed in again, SOS in airplane mode opened SCR-13 with Offline. Once the connection came back, the incident and its start location (taken 4 seconds after the start, 5 m accuracy) reached the backend.
    - The backend logged no warnings or errors.
- Reason:
  - Saving on the phone before anything else keeps the emergency offline and after a restart. Leaving the alerts and location out of the start keeps it within 2 seconds, whatever the network or GPS do.
  - Putting the emergency stage first in the router makes SCR-13 impossible to leave by navigation while the emergency is going on.
- SRS impact:
  - 5.2: geolocator 14.0.1.
  - FR-1: with a screen reader, the SOS button's action starts the emergency without the 2-second hold.

### D-034 · iOS paused; Android only for now
- Date: 2026-12-07 · Step: after E1 · Decided by: the user
- Decision:
  - **Android only, until the user says to resume iOS.** Every step is built and tested on Android. A step counts as done when its Android part is done.
  - **iOS stays in scope.**
    - The `ios/` folder, the iOS files already written (for example `SmsChannel.swift`) and every mention of iOS in the documents and the SRS stay as they are.
  - **Skipped while paused:**
    - Firebase iOS app setup, `GoogleService-Info.plist` and the APNs key.
    - Codemagic builds, including the plan's iOS build checks at F10, J6, V4 and D4.
    - New iOS platform code, for example the Swift message composer for alert SMS in C3.
    - Each skipped item is listed in `CLAUDE.md` §9 under "Paused: iOS (resume when told)", so nothing is forgotten.
  - **The code stays cross-platform:**
    - Shared Dart code never depends on Android-only code.
    - Platform code stays behind the interfaces in `lib/core/platform/`, so iOS can be added later without rewriting anything.
  - **F10:** its Android part (the Home shell, D-032) is done, so F10 is done. Its first iOS build on Codemagic (D-026) moves to the paused list.
- Reason: the team develops and tests on Android, and the 60 % checkpoint is shown on Android phones. The iOS work needs accounts (Apple Developer Program, Codemagic) that aren't ready, and it shouldn't hold up the steps.
- SRS impact: none, iOS remains in scope.

### D-035 · Emergency active screen and "I'm safe" (step E2)
- Date: 2026-12-07 · Step: E2 · Decided by: developer
- Decision:
  - **SCR-13, from the Figma (FR-27, UC-02 6b):**
    - The header "Emergency active" has a small red dot before it (`AppHeader.emergencyDot`). It is decoration only: the title says the same, and screen readers skip the dot.
    - Under it: the start time and the connection chip (E1), then the FR-37 note when the incident couldn't be saved on the phone.
    - **Location card:** "Sharing your location" with "With Ali and Hina" (the contacts selected for SOS sharing, in the order they were added, joined in the user's language), or "Your location" when there are none. Its last line says "Finding your location" until the start location is in, then "Updated 9:41 AM" or "Location unavailable" (FR-36). The map comes with J1, which brings Mapbox (`TODO(J1)`).
    - **Alerts card:** one row per contact selected for SOS sharing, with how the alert went (Push alert, SMS alert, or Not sent yet) and a status chip. A push that succeeded reads **Delivered** (green), because it reached the contact's app; an SMS that succeeded reads **Sent** (grey), because it has only left the phone. The other chips are Pending, Retrying and Failed. Until C1 sends alerts, every row reads Not sent yet / Pending.
    - The screen reads all of this from the phone and updates on every change to the contacts, alerts or location evidence, so C1 to C5 only have to write the rows.
    - **No contact selected for SOS sharing:** a note says no trusted contact gets the alerts and how to add one once the user is safe, and there is no alerts card.
    - **Hold to talk (M5) and Add details (M6)** are not on the screen until V2 and I2 build them (`TODO(V2)`, `TODO(I2)`). The plan suggested one switch per module in `core/config`; there is none, because a switch would only hide buttons that do nothing, which is dead code (CLAUDE.md §5). The result is the same: the checkpoint shows only working controls.
    - **Large text (UI-3):** the status sits at the end of its contact's row; when it doesn't fit beside the name, it moves under it. Two shared widgets changed for this: a status chip's word wraps when the chip gets less room than it needs, and a dialog taller than the screen scrolls.
  - **"I'm safe" (FR-1, CLAUDE.md §4.4):**
    - The green "I'm safe" button opens SCR-15, "End the emergency?", with Cancel and "Yes, I'm safe". When no contact gets the alerts, its message says no one will be told.
    - Cancel, back, or a tap outside the dialog keeps the emergency going.
    - **Confirming:**
      1. The end time (UTC) is saved on the phone, only if the incident has none yet.
      2. The incident with `endedAt` is queued as API-12. The queue keeps one operation per record, so an unsent start is replaced by the ended incident. The backend sets `endedAt` once and pushes "is safe" to the contacts selected for SOS sharing (B7, B8).
      3. The app leaves the emergency and shows Home.
      4. Then the contacts are told (below), without holding up Home.
    - `endedAt` is set once: the phone writes it only where it is empty, an incident already ended is returned unchanged, and the controller runs one ending at a time.
    - A failure to save or queue the end is logged (ERROR) and doesn't keep the user in the emergency. If the save failed, the emergency is read from the phone again at the next start.
    - The app doesn't keep an Ended state of its own (Figure 4.8): ending returns to no emergency, and the ended incident stays on the phone for the incident list (I1).
  - **Telling the contacts that the user is safe (`SafeNotice`):**
    - **Online:** the phone sends nothing more; the backend's push follows API-12.
    - **Offline, or when the phone can't tell:** the phone sends each contact selected for SOS sharing an SMS in the language of the user's profile: "Sara is safe. They ended their emergency on PINGO." (`userSafeSms`). It goes through the existing `SmsSender` (Kotlin `SmsManager`; on iOS the composer, paused, D-034).
    - The ended incident still waits in the queue, so contacts told by SMS may also get the push once the phone is back online. Two messages are better than none.
    - SMS that weren't sent are counted in one WARN line, with no numbers, names or text (CLAUDE.md §4.12). A failure here is logged and never brings the emergency back.
  - **Texts:** 24 new messages in both ARB files. The Urdu wording is reviewed in P3.
- Checked:
  - Tests and analysis:
    - 520 mobile tests pass (45 new); `flutter analyze` and `dart format` report nothing.
    - Mutations: 25 tried. 23 were caught at once. One survivor showed that an SMS the user cancels wasn't tested as "not sent"; a new test now catches it. The other showed that reading a location checked the "available" flag as well as the coordinates, which the phone always keeps together; the extra check was removed. They covered:
      - ending: an incident already ended, the end saved and queued with its time, one ending at a time, Cancel, the contacts told after the state changes;
      - telling the contacts: online sends nothing, offline or unknown sends, the user's language, only active contacts with SOS sharing, failures and cancelled SMS counted;
      - the phone: the end written only once, the overview following alerts and location, the alerts of this incident only, the newest location, recipients in the order they were added;
      - the screen: the no-contacts note and dialog, Delivered versus Sent, Finding versus unavailable, the header dot, the joined names, the chip at the row's end, the dialog scrolling, the chip wrapping.
  - On the Android 16 emulator:
    - A script made two test accounts: the owner, and a contact who accepted the owner's invite by API with SOS alerts on. The owner signed in on the emulator, finished "Before you start", and Contacts showed the contact as Active.
    - A held SOS opened SCR-13: the red dot, "Started 10:26 PM", Online, "Sharing your location / With Bilal Contact", and under Alerts "Bilal Contact · Not sent yet · Pending", then "I'm safe". Google's Location Accuracy dialog opened again (D-033); it was turned on, but after the 10-second limit, so the card said "Location unavailable".
    - **Layout found on the phone:** in the first build the Pending chip sat in the middle of its row, because the first large-text fix gave the chip half the row. The row now wraps instead (above), and the next build showed the chip at the end.
    - After the app was reinstalled and opened again, SCR-13 was the first screen.
    - "I'm safe" opened SCR-15, "End the emergency? Your contacts will be told you're safe." Cancel kept SCR-13. "Yes, I'm safe" showed Home, and the backend had the incident's `ended_at` at the moment of confirming.
    - **Offline:** a second SOS showed "Updated 10:32 PM" on the location card. With Wi-Fi and mobile data off (airplane mode would also have stopped SMS), the chip said Offline. Confirming showed Home, and the phone's sent messages had "Sara Owner is safe. They ended their emergency on PINGO." to the contact's number. The backend had no end yet. Once the connection came back, the end reached it with the time of confirming, not of reconnecting, together with both start locations.
    - The contact had no push ID, so the backend sent no push; the "is safe" push itself was checked in F8.
    - The backend logged no warnings or errors. Both test accounts were deleted from Firebase and the database, and the app's data from the emulator.
- Reason:
  - The screen shows the state the phone keeps, so it is right offline and after a restart, and later steps fill it without changing it.
  - Ending on the phone first and telling the contacts afterwards means a slow network or SMS can never keep the user in the emergency.
- SRS impact:
  - SCR-13: no map until J1. The Hold to talk and Add details buttons appear with V2 and I2.
  - FR-1, UC-02 7b: offline, contacts are told by SMS and may later also get the push.

### D-036 · Safety check and escalation (step E3)
- Date: 2026-12-07 · Step: E3 · Decided by: developer
- Decision:
  - **Who starts a check (BR-1, CLAUDE.md §4.1–4.2):** only journey monitoring (J4: route deviation, delay) and risk detection (R1: risk threshold), through `EmergencyController.startSafetyCheck(reason, journeyId:)`. A manual, hardware or discreet SOS never starts one. Neither caller exists yet, so a **debug-only trigger** at `/dev/safety-check` (like the widget gallery, D-027) starts a `risk_threshold` check 10 seconds after its button is pressed, so the app can be sent to the background first. It is registered only in debug builds and is English only.
  - **One thing at a time:** no check starts while an emergency is going on, while an SOS is starting, or while another check waits.
  - **SCR-12, from the Figma:** its own screen and router stage (`AppStage.safetyCheck`, `/safety-check`), like SCR-13. The Figma draws it as a card over the journey screen; as a stage, it comes before every check of the phone, can't be left, and is the first screen again after a restart (REL-2). The card sits on the scrim colour: a countdown ring with the minutes and seconds left (read out as "60 seconds left"), "Are you safe?", the reason in one line (one text per reason), the green "I'm safe", the red "I need help", and "If you don't answer before the timer ends, help is sent automatically."
  - **The response time** is the user's own `safetyCheckTimeoutSeconds` from the profile on the phone (BR-2, A5.1: 15–300 s, default 60). If it can't be read, the check still runs, with the A5.1 default of 60 s (`AppConstants.safetyCheckFallbackTime`), and a WARN or ERROR is logged.
  - **The deadline** is the check's start time plus the response time; it doesn't move with a restart. A Dart timer in `EmergencyController` ends the check when the deadline comes. After a restart, a check whose deadline has passed escalates at once.
  - **Outcomes (FR-5, FR-6, CLAUDE.md §4.5):**
    - "I'm safe": the check closes as `safe` with the answer time, and the app goes back to where the user was (monitoring goes on).
    - "I need help": the emergency starts (trigger `safety_check`), then the check closes as `help` with the answer time and the incident's ID; SCR-13 opens and the alerts follow, as for an SOS.
    - No answer: the same, closed as `no_response`, with no answer time.
    - The emergency starts **before** the check is closed, so the alerts are not held up (PER-4). The first answer wins: the user's or the timer's.
    - **An SOS while a check waits (or is starting) counts as "I need help".** It doesn't start a second emergency.
  - **Kept and synced:** the check is a RiskEvent row on the phone from the moment it starts (outcome `pending`) and is queued as API-11 `PUT /risk-events/{id}` when it starts and again when it closes; the queue keeps one operation per record, so the closed check replaces an unsent pending one (BR-13). It is a normal-priority operation (part of the journey summary, CLAUDE.md §4.6), so an incident it led to (emergency priority) reaches the backend first; API-11 needs it there. Saving, queueing and the notification can each fail on their own: the failure is logged (ERROR, with no reason text or location) and the check goes on (BR-14).
  - **Notification:** while a check waits, the phone shows a notification on a new "Safety checks" channel (high importance): "Are you safe?" with the reason and "Open PINGO to answer, or help is sent automatically." Tapping it opens the app, which shows SCR-12. It is taken away when the check closes. It is in the phone's language until the language choice is kept (`TODO(P2)`, like F8's pushes). No full-screen intent: a check must not take over a locked phone that someone else may be holding.
  - **Texts:** 10 new messages in both ARB files. The Urdu wording is reviewed in P3.
  - **Shared code:** `TimerStarter` moved to `core/time/timer_starter.dart` with a provider, so the controller's timer is faked in tests; `notificationIdFor` moved to `local_notifications.dart` (used by pushes and checks); `LocalNotifications.cancel`; `runIsolated` (`domain/isolated_step.dart`) shared by the emergency and safety check services.
  - **In the background (FR-6):** the timer runs while the app's process runs. Seconds after the user leaves the app, Android keeps it as the previous app, and the check escalates on time. Once other apps are in front, Android 14 and later **freeze** a cached app, and its timer waits until the app is opened, when the check escalates at once. Safety checks are started only by journey monitoring (J4) and risk detection (R1, which runs only during an active journey), and both run inside the journey's foreground service (J3, ADR-13, A3.13). A process with a foreground service is never frozen, so in use the check escalates on time. J3's "Done when" now includes that check. E3 adds no service or alarm of its own: it would duplicate J3's service, and A3.13 is decided at J3.
- Checked:
  - Tests and analysis:
    - 580 mobile tests pass (60 new); `flutter analyze` and `dart format` report nothing.
    - The tests cover: the three outcomes; the user's response time and the default when it can't be read; the deadline kept across a restart, and an overdue check escalating at once; the timer stopped by an answer, and the first answer winning; one check at a time and none during an emergency; an SOS while a check starts or waits; the incident queued before the check; each failure (save, queue, notification) logged without stopping the check; the API-11 body; the notification texts in English and Urdu; SCR-12's texts, countdown, buttons, screen-reader labels (UI-7), twice the text size on a small phone (UI-3) and Urdu right to left (UI-6); PER-4 (each of 10 escalations hands over to the alerts within 3 s while the location hangs).
    - Mutations: 37 tried, all caught. They covered the time left, the answer time, the link to the incident, the trigger, the deadline, the response time and its warning, the notification shown and taken away, saving and queueing, the store's filters and order, the queue priority and wire names, each guard in the controller (check while an SOS starts, SOS while a check starts or waits, the timer stopped, alerts after escalation, one answer, sign-out, restore), the screen's buttons and screen-reader nodes, the router stage, the countdown format and the plugin's cancel.
    - A screen-reader test found that the card read as one heading (the countdown, title, reason and note merged into one node); the title and the countdown are now their own nodes.
  - On the Android 16 emulator, with a test account (and a contact) made by a script, and the debug trigger:
    - **In the app:** SCR-12 matched the Figma, counting down from 0:54 (the trigger's wait included). The notification "Are you safe?" with the reason was on the "Safety checks" channel. "I'm safe" showed Home and took the notification away; the backend had the check as `safe` with the answer time, and no incident.
    - **"I need help":** SCR-13 opened; the backend had an incident with trigger `safety_check` and the check as `help`, with the answer time and the incident's ID. Ending it with "I'm safe" worked as in E2.
    - **No answer, app in the background** (Home pressed before the check started): the check and its notification started in the background; exactly 60 s later the backend had the incident and the check as `no_response`, with no answer time, and the notification was gone.
    - **No answer, other apps in front:** Android froze the app (`isFrozen=true`); 100 s after the start the check was still pending. Opening the app escalated it at once (above).
    - **Restart:** force-stopped during a check and opened again at once, the app showed SCR-12 with the time it had left (47 s). Force-stopped and opened after the deadline, it opened on SCR-13 and the backend had the `no_response` check. (Android removes a force-stopped app's notifications, and a restart doesn't show it again: SCR-12 is the screen then.)
    - The backend logged no warnings or errors. Both test accounts were deleted from Firebase and the database, and the app's data from the emulator.
- Reason:
  - A stage screen, like SCR-13, keeps the check in front of everything and makes it survive a restart without extra code.
  - Starting the emergency before closing the check puts the alerts first (PER-4); keeping the check on the phone from its start means nothing is lost if the app is closed.
  - Treating an SOS during a check as "I need help" gives the user one emergency, not two.
- SRS impact:
  - SCR-12: its own screen over a dimmed background, not a dialog over the journey screen.
  - FR-5, FR-6: a pressed SOS while a check waits answers it with "I need help".
  - 5.1 Algorithms (D1): safety check and escalation, as described above.

### D-037 · Hardware SOS on Android (step E4)
- Date: 2026-12-08 · Step: E4 · Decided by: team (listener, where the switch is kept, its default) and developer (the rest)
- Decision:
  - **The pattern (A5.9, FR-2):** the power button pressed **3 times within 3 seconds** (`AppConstants.powerButtonSosPresses`, `powerButtonSosWindow`). Android tells apps about the power button only as the screen turning on or off, so each of those counts as a press, with the time since the phone started. `PowerButtonPattern` (Dart) matches it: the third press no more than 3 s after the first; after a match the count starts again. Any other sequence starts nothing (UC-03 E2).
  - **Same workflow as E1:** a match calls `EmergencyController.activateHardwareSos()`, which is the SOS button's code with trigger `hardware`: one emergency at a time, and while a safety check waits it answers the check with "I need help" (D-036).
  - **When it starts nothing (UC-03 preconditions):** before sign-in, and before onboarding is done on this phone (the pattern is logged as ignored, WARN). While SCR-08 blocks the app (FR-55) it **does** start the emergency: FR-55 lets an emergency go on with the functions that still work, and a person in danger can't fix a setting first.
  - **Listening with the app closed and the phone locked (team: Kotlin service):** while the switch is on, a small Kotlin foreground service, `PowerButtonService`, keeps the app's process and Dart code running, with an ongoing low-importance notification "Power-button SOS is on: Press the power button 3 times within 3 seconds to start SOS." on its own "Power-button SOS" channel; tapping it opens the app. Its type is `specialUse` (no other Android type fits listening for a button), with the reason in the manifest. The app now has **one Flutter engine per process** (`AppEngine`): the service starts the Dart app without a screen when needed, and `MainActivity` shows the same engine instead of making its own, and leaves it running when it closes. The app's platform channels are registered once, on that engine; `UnusedAppSettingChannel` now opens the phone's settings from the app's context.
  - **After a restart or an update:** `PowerButtonBootReceiver` starts the service again on `BOOT_COMPLETED` and `MY_PACKAGE_REPLACED`, so it works before the app is opened. (Android sends `BOOT_COMPLETED` only after the phone is first unlocked.)
  - **The switch (team: phone only, off by default):** "Power-button SOS" on SCR-27 Safety settings. Kotlin keeps it in the app's own preferences, with the notification texts, so the boot receiver can read both before Dart runs. It is not synced and not in the backend; it starts **off**. Signing out turns it off. A refused turn-on (Android can refuse to start the service) leaves it off with a message under the switch. At start-up the app reads it and, if on, sends the notification texts again in the current language; if the service is already running (it may have started the app), only its notification text changes, as Android can refuse a second start from the background.
  - **iOS (CLAUDE.md §7):** the switch is hidden; `PowerButton.isAvailable` is false, and nothing is asked of the phone.
  - **SCR-26 and SCR-27 (Figma), only what E4 needs:** the Settings tab now opens SCR-26 with its Safety settings row ("Safety check, journey, battery"); SCR-27 has the "Other" section with the power-button row and switch. The profile card, Privacy, Profile backup, Language, Sign out, and the response time, route deviation, delay and low-battery rows come with P2 (`TODO(P2)`).
  - **Code:** Dart reaches the Kotlin code only through `PowerButton` in `lib/core/platform/` (method channel `com.fyp.safetysystem/power_button`, event channel `…/presses`); `PowerButtonSosService` (domain) holds the rules and the logs; `PowerButtonSosController` (`powerButtonSosProvider`) holds the switch for SCR-27 and is started in `bootstrap.dart`. No new dependency.
  - **Texts:** 10 new messages in both ARB files. The Urdu wording is reviewed in P3.
  - **A3.13 settled early:** the team chose the Kotlin foreground service, so J3 keeps a journey running the same way (adding the `location` service type) rather than through geolocator's notification.
- Checked:
  - Tests and analysis:
    - 638 mobile tests pass (58 new); `flutter analyze` and `dart format` report nothing; the debug APK builds.
    - The tests cover: the pattern's boundaries (exactly 3 s matches, 3.001 s doesn't, old presses drop out, the count starts again); the platform code's methods, arguments, press times and failures; the Kotlin, manifest and engine wiring; start-up off, on, unreadable and on a phone without it; turning on and off, a refusal, two changes at once; sign-out; a new language; the pattern starting a `hardware` emergency, two presses, a non-matching sequence, the switch off, a second pattern during the emergency, before onboarding, while blocked, and while a safety check waits; SCR-26 and SCR-27's rows, switch, refusal message and the hidden switch on iOS, screen-reader labels and contrast (UI-7), twice the text size on a small phone (UI-3) and Urdu right to left (UI-6).
    - Mutations: 33 tried, all caught. They covered the pattern's window, count and restart; each guard and log of the service (phone without it, listening again, read failure, sign-out, the pattern, the stage check); the controller's language update, one change at a time, stopping the presses, unknown state, sign-out, blocked and onboarding stages and the hardware trigger; the notice texts and language; the screen's row tap, hidden switch and error message; and the platform code's availability, arguments, press times and failures.
  - On the Android 16 emulator, with a test account (and a contact) made by a script:
    - SCR-26 and SCR-27 matched the Figma. With the switch **off**, three presses (`input keyevent 26`) with the screen off started nothing.
    - Turned **on**: `PowerButtonService` ran in the foreground with the `specialUse` type, and the notification showed in the shade (Android shows a service's notification after a few seconds).
    - **App swiped away from recents, screen off, three presses:** the backend had an incident with trigger `hardware`; opening the app showed SCR-13 with the start time and location. "I'm safe" ended it (end time on the backend).
    - **Two presses** started nothing.
    - **Reboot, app not opened:** the boot receiver started the service in the foreground and the Dart app ran with no screen; three presses started a `hardware` emergency on the backend; opening the app showed SCR-13 on the same engine, and the switch on SCR-27 showed on.
    - **The shared engine:** Back on Home closed the screen and reopening worked; the tabs worked; with "Pause app activity" turned on, SCR-08 blocked the app and "Open phone settings" opened PINGO's "Unused app settings" page; turning it back off unblocked the app.
    - Turned **off**: the service and its notification were gone, and three presses started nothing.
    - Both test accounts were deleted from Firebase and the database, and the app's data from the emulator.
  - Still to do by the team: the "Done when" check on a **real Android phone with the screen locked** (a PIN or pattern set), including after a restart.
- Reason:
  - A foreground service is the only way Android lets an app hear the screen turn on and off with the app closed and stay unfrozen (Android 14+ freezes cached apps, D-036). Running the one engine in it means the emergency starts through exactly the same Dart code as the SOS button, so there is no second implementation to keep in step.
  - Keeping the switch on the phone keeps the backend and the API unchanged, and lets the boot receiver read it without the network or Dart.
  - Off by default and an always-visible notification mean the app never listens to the power button without the user knowing.
- SRS impact:
  - FR-2, UC-03, HI-2: the configured pattern is 3 presses within 3 s, seen as screen on/off events; while the app is blocked (FR-55) the pattern still starts the emergency.
  - SCR-27: the power-button switch is a setting of this phone (not in the 4.4 data or API-03), off until the user turns it on; while it is on, Android shows an ongoing notification. Hidden on iOS (development note, CLAUDE.md §7).
  - ADR-13 / A3.13: the background service is the app's own Kotlin foreground service, decided at E4.
  - For D4 (release): Google Play asks for a declaration of the `specialUse` foreground service.

### D-038 · Discreet SOS: a triple tap on the Home greeting (step E5)
- Date: 2026-12-08 · Step: E5 · Decided by: team (the action, B-1) and developer (the rest)
- Decision:
  - **The action (B-1, team):** a quick **triple tap on the greeting** at the top of SCR-09 Home (the "Good evening" line and the user's name): **3 taps within 1.5 seconds** (`AppConstants.discreetSosTaps`, `discreetSosWindow`; the 1.5 s is the developer's choice, and the team can change it there). It works the same on Android and iOS and needs no new permission. Fewer taps, or slower ones, start nothing (FR-3 invalid input). `PressPattern` matches it; the E4 power-button pattern now uses the same class (renamed from `PowerButtonPattern`).
  - **Same workflow as E1:** a match calls the SOS button's code with trigger `discreet`: the incident is saved on the phone and queued (API-12) first, then the alerts (M4) and the start location follow; one emergency at a time.
  - **Minimal visible indication (FR-3):** the emergency starts **quiet** (`EmergencyActive.quiet`). The router leaves the user where they are: Home looks exactly the same, and the tabs still work. Nothing on the screen shows that the greeting can be tapped, and a screen reader doesn't offer it as a control (screen-reader users have the SOS button and power-button SOS). There is no sound or vibration. The only sign is Android's own location-in-use icon in the status bar while the start location is taken. While it is quiet, no safety check starts, as for any emergency. Tapping on again changes nothing.
  - **When SCR-13 shows:** when the user comes back to the app after it was out of view (another app, the home screen or the lock screen), after a restart, or when they hold SOS or use power-button SOS (which start no second emergency). A dialog or the notification shade over the app doesn't count, so neither gives it away. Then "I'm safe" ends it as usual. Android tells the app it is out of view when it stops the app's screen, usually about a second after the user leaves it (at most about 10 s): coming back sooner shows SCR-13 at the next return instead.
  - **Code:** `EmergencyController.discreetTap()` (time from `clockProvider`); `EmergencyService.start` makes a `discreet` start quiet; `AppStage.of` sends only a shown emergency to SCR-13; the controller shows a quiet one on `AppForeground.shown` (new: the app came back into view after it was hidden, paused or detached; `resumed`, which FR-55's re-check uses, is unchanged) and after an SOS of another kind; on Home a `GestureDetector` around the greeting (the whole greeting area, left out of the semantics tree). A restart reads the emergency back as shown (REL-2). No new dependency and no new texts.
- Checked:
  - Tests and analysis:
    - 663 mobile tests pass (25 new); `flutter analyze` and `dart format` report nothing; the debug APK builds.
    - The tests cover: the 3-in-1.5 s pattern and its boundaries next to the power-button one, and power-button presses spread over the whole 3 s; the lifecycle (a dialog is resumed but not shown; a return from another app or the lock screen is shown, each time; a dialog after a return doesn't count again; a closed screen opened again is shown); a `discreet` start being quiet and every other trigger shown; the controller (a triple tap starts a quiet `discreet` emergency with its alerts and location, also with taps half a second apart; two or slow taps start nothing; tapping on keeps it quiet; a dialog keeps it quiet and a return shows it; the SOS button and the power-button pattern show it without a second emergency, also an SOS held while it starts; no safety check while quiet; a restart shows it); the stages with a quiet emergency; and on Home: Home stays and the tabs work, a tap beside the words of the greeting counts, two or slow taps start nothing, a return shows SCR-13, holding SOS shows it, and the greeting has no tap action for a screen reader (UI-7).
    - Mutations: 25 tried, all caught (three only after a test was added for them: the power-button window through the service, taps half a second apart, and a tap beside the words). They covered the pattern's window, count and restart; the triple-tap count and window; the power-button service's window; the lifecycle's resumed, shown and out-of-view steps; the quiet flag in `shown()` and in equality; the service's quiet rule; showing after another SOS but not after a tap; `shown` instead of `resumed`; the controller's pattern, trigger, window and time units; the stage rule; and the greeting's screen-reader exclusion, tap area and action.
  - On the Android 16 emulator, with a test account (and a contact) made by a script:
    - Two taps, and three taps 0.8 s apart, started nothing.
    - A quick triple tap left Home exactly as it was (only Android's location icon appeared); the backend had an incident with trigger `discreet` and its start location. The tabs worked, and the notification shade opened and closed without showing it.
    - Home button, then back: SCR-13 showed once Android had stopped the app's screen (about 1.4 s after leaving). Coming back within 4 s once, while Android had not yet stopped it, kept Home, and the next return showed SCR-13.
    - With a PIN set (removed afterwards): triple tap, power button, unlock: SCR-13 showed.
    - Holding SOS on the quiet Home showed SCR-13 and started no second incident. A restart (force stop, or a reinstall) with a quiet emergency showed SCR-13. "I'm safe" ended each one (end time on the backend).
    - Once, after reinstalling, Home showed at start-up with an emergency going on, and SCR-13 came only at the next return; it didn't happen again in five more restarts, so the cause is unknown. The team should note it if it is seen again.
    - Both test accounts were deleted from Firebase and the database, and the app's data from the emulator.
- Reason:
  - The greeting is on the screen the user sees most and looks like plain text, a triple tap is quick to do with one thumb without looking for a button, and a single or double tap can't start it by accident.
  - Keeping the screen unchanged until the user comes back means someone watching the screen sees nothing. Showing SCR-13 at the next return still lets the user see who was alerted and say "I'm safe".
  - A dialog or the shade doesn't count as a return, because a permission prompt or a glance at notifications would otherwise give the emergency away.
- SRS impact:
  - FR-3: the discreet action is a quick triple tap (3 taps within 1.5 s) on the greeting on Home; the emergency starts without the screen changing, and SCR-13 shows when the user next comes back to the app, restarts it, or starts an SOS another way.
  - UC-02 flow 2a and SCR-09: the greeting is also the discreet SOS; nothing marks it.
  - Section D1 "FR-3 Discreet activation: name the action" is answered here.

### D-039 · Alert orchestration (step C1)
- Date: 2026-12-08 · Step: C1 · Decided by: developer
- Decision:
  - **Where:** a new M4 feature, `lib/features/alerts/`. `AlertOrchestrator` is the `EmergencyCommunicator` that E1 left as a placeholder. `EmergencyService.followUp` runs it right after the incident is saved and queued, next to the start location, so neither delays the other (PER-4).
  - **Who (BR-6, BR-18):** the active contacts with SOS sharing on of the incident's user, as kept on the phone, in the order they were added (`sosRecipientsOf`, now in `core/database/`). With none, nothing is sent and one WARN is logged; SCR-13 already tells the user what is missing (FR-22 invalid input, D-035).
  - **Channel (BR-5):**
    - **Online:** one push request (`PushAlertChannel`, API-18 in C2) for all the contacts, with a new attempt ID from the phone (BR-13). Each contact's result is kept as their push alert: the backend's ID, its status, one attempt.
    - **Online is the connection as the phone reads it.** One it can't read counts as offline, as for E2's "is safe" SMS; both now use `ConnectivityMonitor.isConnectedOrAssumeOffline`.
    - **SMS for anyone the push didn't reach:** a contact whose result isn't `successful`, a contact missing from the answer, or every contact when the request fails (backend unreachable or refused). Offline, every contact.
    - **SMS only when the phone can send one** (`SmsAlertChannel.isAvailable`: cellular service, the SMS permission, a phone that sends SMS; C3). When it can't tell, it tries: a failed SMS is kept and retried, while one held back might never go.
    - **No channel:** nothing is sent and no alert row is made. The contacts show "Not sent yet · Pending" on SCR-13 (FR-27: a result not yet known is pending), one WARN is logged, and C4 retries them (FR-25). A contact whose push failed keeps "Push · Failed" when no SMS can go.
  - **SMS one after another,** because iOS can show only one pre-filled message at a time. Each is kept as `pending` (no attempt yet, the phone's ID) before it goes, then as `successful` or `failed` with one attempt and a reason: `sms_not_sent`, or `sms_cancelled` when an iOS user closes the message. An SMS that throws counts as failed and doesn't stop the others (FR-26).
  - **One alert per contact on the phone** (the table's unique key, D-017): a later alert for a contact replaces their row, ID included. The SMS after a failed push takes its place, so SCR-13 shows the channel and status now in use. The backend keeps the failed push, with its reason.
  - **BR-14:** keeping an alert on the phone can't stop it: a save that fails is logged at ERROR, and the alert still goes.
  - **Logs (SEC-8):** counts only, never a phone number: INFO when all were pushed; WARN for how many wait or weren't sent; ERROR for a failed push request, an SMS that threw, and a connection or SMS state the phone couldn't read.
  - **Until C2 and C3:** the app's push and SMS channels are placeholders (`TODO(C2)`, `TODO(C3)` in `alerts_providers.dart`): the push reaches no one and no SMS can go, so every alert waits as pending, as now. C2 must make sure the incident has reached the backend before API-18, because API-18 answers 404 for an incident it doesn't have yet and every contact would then get an SMS. SMS alerts reach the backend with API-19 in C3.
  - **Shared helpers moved to `core/`:** `runIsolated` (`core/logging/run_isolated.dart`) and `sosRecipientsOf` (`core/database/sos_recipients.dart`), because M1 and M4 both use them. No new dependency and no new texts.
- Checked:
  - 688 mobile tests pass (25 new); `flutter analyze` and `dart format` report nothing.
  - The tests cover: online, three contacts pushed with one request and no SMS (FR-26); a contact the push failed for, one still pending, and one missing from the answer each get an SMS while the others don't; the backend unreachable, so all get an SMS; an answer for a contact not selected on the phone is ignored (BR-6); offline, each SMS kept as pending and then sent, with its times; an unreadable connection goes by SMS; SMS failed and cancelled kept with their reasons; an SMS that throws stops no other; the SMS go one at a time; SMS tried when its availability can't be read; the SMS log counting only the SMS tried; no channel, nothing sent or kept and a WARN; a failed push kept when no SMS can go; no contact selected; a failed save still sends (BR-14); no phone number in the log (SEC-8); the store's recipients (BR-6, BR-18) and its one-row-per-contact replace, also as SCR-13 shows it; and the wiring, with the placeholders leaving the alerts pending.
  - Mutations: 32 tried, 31 caught. The one left was the total in the "n of m SMS were not sent" log line, which counted every contact; it now counts only the SMS tried, with a test. They covered: who is alerted; push or SMS by the connection; the not-reached rule (failed, pending, missing); the request failing; the attempt ID; each push field kept; SMS only when available, and tried when unknown; pending before sending; the SMS status, reasons and attempt time; a throwing SMS; one at a time; saves isolated; an unreadable connection; the store's replace target, fields and recipients; the placeholder SMS channel; and E2's SafeNotice on the shared connection check.
  - No emulator check: nothing on the screen changes until C2 and C3 replace the placeholders.
- Reason:
  - One push request for all contacts matches API-18, and the backend already makes sure no contact gets the same alert twice (D-017).
  - Falling back to SMS per contact, not all at once, means a contact who has the app but no push token still hears in time, without texting everyone the push already reached.
  - Waiting with no row keeps "Not sent yet" true on SCR-13, and C4 can tell what is owed from the contacts and their alerts.
- SRS impact:
  - 5.1 Algorithms (alert channel choice): with internet, one push request; an SMS from the phone to every contact it didn't reach (or to all without internet) when the phone can send one; otherwise the alerts wait as pending for a retry.

---

### D-040 · Push alerts and the contact's emergency screen (step C2)
- Date: 2026-12-08 · Step: C2 · Decided by: developer
- Decision:
  - **Push channel:** `PushAlertApi` replaces C1's placeholder. It sends API-18 straight to the backend, not through the queue, because its answer decides who gets an SMS instead (D-039).
    - **The incident first:** API-18 answers 404 for an incident the backend doesn't have yet, and the queue may not have sent it yet. So the channel first sends API-12 itself, with the same body as the queue (`incidentRequest`). The backend stores it once (BR-13) and keeps an end time it already has (D-016). If that request fails, the push counts as failed, and C1's SMS rule applies.
    - **The location in the alert (FR-22):** the newest location the phone has kept for the incident (`AlertStore.latestLocationOf`), or none. The alert never waits for a fix (PER-4). The start location is taken at the same time (E1), so the first alert usually goes without one; contacts see it on SCR-20 once it syncs (API-13). A location the phone can't read is logged at ERROR, and the alert goes without it (BR-14).
  - **SCR-20 "Emergency alert received"** from the Figma (node 13:57):
    - the header "<name> needs help" with the red dot, the same words as the notification;
    - a "Latest location" card: the coordinates (4 decimal places, left to right also in Urdu) and "Recorded <time>", or "No location shared yet";
    - a back arrow instead of the bottom navigation, because it opens on top of the tabs.
    - The map (J1), the SOS voice status (V3) and Hold to talk (V2) come with their steps (`TODO`s), as on SCR-13.
  - **Where the data comes from:** API-21, read from the backend each time. Nothing is kept on the phone: the device tables (SRS 4.4) hold no other user's emergency or location.
  - **Refresh (FR-24):**
    - when it opens, then every 15 s while open (A5.7: as often as the location is shared);
    - at once when a push about this emergency arrives, which restarts the 15 s wait;
    - one request at a time;
    - it stops when the screen closes or the emergency is over.
  - **What it shows:**
    - **Loading:** the title "Emergency alert" and no card.
    - **Going on:** the name, the dot and the card.
    - **Over:** the emergency is no longer in API-21 because the person ended it or no longer shares it with this contact (BR-7). The screen shows "This emergency has ended, or is no longer shared with you.", the title "Emergency alert", no dot, and stops refreshing. An "is safe" push refreshes at once, so it shows over straight away.
    - **Offline (FR-42):** when the backend can't be reached, a strip says so and the last location stays. If no answer has come yet, only the strip shows. This isn't logged, because it's expected. A refusal or an answer the app can't read is handled the same way and logged at ERROR, with no location in the log (SEC-8).
  - **Opening it (`AlertOpener`):**
    - it opens on a tap on the "needs help" or "is safe" notification (its payload is the incident ID; `LocalNotifications.taps`);
    - on a tap that started the app (`launchTap`, after the first frame);
    - on an emergency alert push arriving while the app is on screen (the notification shows as well, F8).
    - It opens only from the main screens (`AppStage.ready`). During the user's own emergency, safety check or onboarding nothing opens, because their own emergency comes first; the notification of a push that arrives then stays for later.
    - The emergency already on top isn't opened again; another one opens on top of it, and back returns to the first.
  - **Texts and tokens:** 6 new texts in both ARB files; the title reuses the notification's "{name} needs help". One new text style, `cardValue`. A new formatter, `coordinatesOf` (`core/formatting/`). No new dependency.
  - **For C4:** API-18 answers 400 once the emergency has ended, so retries must stop when the incident has ended.
- Checked:
  - 742 mobile tests pass (54 new); `flutter analyze` and `dart format` report nothing.
  - The tests cover:
    - **Push channel:** API-12 before API-18, with the attempt ID, the coordinates and the accuracy, or nulls without a location; API-18's answer read, with an unknown status or a malformed answer refused.
    - **The latest location on the phone:** the newest one; one that was unavailable, a typed detail with coordinates, and another incident's location passed over; a time saved in local time read back in UTC. The orchestrator sends it, and a failed read is logged and the alert still goes.
    - **API-21:** read in UTC; with no location; an empty list; malformed answers; the backend unreachable.
    - **The reader:** listed means going on; not listed means over (BR-7); unreachable keeps what is shown, unlogged; a refusal or an unreadable answer keeps it and is logged (SEC-8); a view that may be out of date differs from a current one, so the screen redraws.
    - **The refresh:** the first read; every 15 s; over stops it; offline keeps the view and keeps asking; a push about the emergency reads at once and restarts the wait; an "is safe" push shows it over at once; other pushes ask for nothing; one request at a time; closing stops it, also with an answer that comes after.
    - **The opener:** a tap, a tap that started the app and an alert arriving on screen open SCR-20; "is safe" and unknown pushes don't; the emergency on top isn't opened twice and another opens on top; nothing opens during the user's own emergency or before sign-in, and nothing is left underneath.
    - **SCR-20:** the name, dot, location and time; no location yet; the 15 s update; over; the offline strip and its recovery; unreachable at first; closing stops the refresh; the card read as one item; the tap target, label and contrast guidelines; twice the text size on a small phone; Urdu right to left, with the coordinates left to right.
    - **Notifications and formats:** the payload is the incident ID; coordinates with 4 decimal places.
  - Mutations: 45 tried, 39 caught. Nine of the 39 were caught by tests that no longer finished; the same files pass in 7 s on the unchanged code. Of the other 6:
    - four are now caught by new or stronger tests:
      - a view that may be out of date compared equal to a current one, so Riverpod (which notifies only on `!=`) would never have shown the offline strip;
      - the opener without its stage check, whose redirected push left a second copy of the screen underneath (the tests now count screens off-screen too);
      - the store without its location-type filter;
      - a location saved in local time.
    - One was redundant code: `.toUtc()` on API-21 times, which `DateTime.parse` already reads in UTC. It is removed, as in `account_api.dart`.
    - One is equivalent today: `MergeSemantics` on the location card. While the card is the only content, a screen reader groups it the same way without it. It stays for when the map and Hold to talk join it, as on SCR-13's cards.
  - On two Android 16 emulators (owner on one, contact on the other, the contact active with SOS sharing on):
    - **Contact's app in the background:** holding SOS showed "Sara Owner needs help" on the contact's phone 3.5 s after the hold, and SCR-13 showed "Push alert · Delivered". Tapping it opened SCR-20 with the location and "Recorded 10:29 PM".
    - **Refresh:** a newer location added on the backend showed 15 s later.
    - **Offline:** the strip showed at the next refresh and kept the last location; it cleared at the first refresh after reconnecting.
    - **"I'm safe":** SCR-20 showed it over 3.3 s after the owner confirmed (the "is safe" push, not the timer), and "is safe" replaced the notification.
    - **App open on Home:** a new SOS opened SCR-20 by itself 2.7 s later. It first said "No location shared yet", and the start location came in at the next refresh.
    - **App closed:** with the process stopped, the push arrived in 3.4 s, and tapping the notification started the app on SCR-20; back went Home.
    - On the backend: one successful push per contact and emergency, with one attempt each, and each emergency ended once.
    - One Android behaviour seen: with two of the app's notifications in the shade (an earlier "is safe" and a new "needs help"), Android grouped them, and a tap on the group's summary row opens the app on Home, because Android gives the summary a plain launch intent of its own. Tapping the notification itself, or a single notification, opens SCR-20.
    - The test accounts and their rows were deleted afterwards.
- Reason:
  - Sending the incident before API-18 means a contact with the app is reached by push straight away, instead of every contact getting an SMS whenever the queue is behind.
  - Reading API-21 each time keeps another user's location off this phone. Refreshing at the rate the location is shared, and on each push, keeps the screen as fresh as the data without extra requests.
  - "Over" can't tell an ended emergency from one no longer shared (API-21 lists only what is shared now), so its wording covers both.
- SRS impact:
  - FR-24: the contact's screen asks for the latest location every 15 s while it is open, and at once on a push about the emergency.
  - SCR-20: once the emergency is over or no longer shared, the screen says so and stops updating; it has a back arrow instead of the bottom navigation.

### D-041 · SMS fallback with a Google Maps link (step C3)
- Date: 2026-12-08 · Step: C3 · Decided by: developer
- Decision:
  - **SMS channel:** `AlertSms` replaces C1's placeholder (D-039). On Android it sends the alert automatically through F9's `SmsChannel.kt` (`SmsManager`, in parts when long). C1's rules stay: one SMS at a time, to the contacts the push didn't reach, or to all of them offline.
    - **Result (FR-27):** "Sent" (`successful`) means the phone's network accepted the SMS. Delivery reports are not used: FR-27's statuses have no "delivered", and many networks (and the emulator) never send one. The plan's "sent and delivered results" therefore stops at sent. A refused SMS, for example to an invalid number, is kept as `failed` (`sms_not_sent`) and shows on SCR-13.
  - **Text (CI-5):** in the language of the user's profile, not the phone's (CLAUDE.md §4.16). The texts come from the ARB files (2 new texts in both):
    - English: "Sara Owner needs help. They started an emergency on PINGO. Location at 11:25 PM: 33.6844, 73.0479 https://www.google.com/maps/search/?api=1&query=33.6844%2C73.0479".
    - The coordinates have 4 decimal places (about 11 m), as on the screens (`coordinatesOf`). The link is the CI-5 form (`mapLinkOf`, `AppConstants.mapLinkPrefix`). The time is when the phone found the location, so the contact can tell how old it is.
    - Without any location: "Sara Owner needs help. They started an emergency on PINGO. Their location isn't available."
  - **Which location (FR-23, PER-4):** the SMS goes as soon as the alerts start, so it never waits for a new fix. It carries the newest location the phone kept for the emergency, or else the last location the phone found (`LocationSource.lastKnown`), or else none. A location the phone can't read is logged at ERROR and the SMS goes without it (BR-14).
  - **When the phone can send (FR-23, BR-5):** `SmsSender.canSend` asks Android for the SMS permission, an SMS-capable phone, a ready SIM and a mobile network (an operator). Without them, C1 keeps the alerts as pending for C4's retries. If the phone can't tell, the SMS is tried anyway: a failed SMS is recorded and retried, while one held back might never go.
  - **Sync (API-19):** each SMS result (`successful`, or `failed` with its reason) is queued as `alert:<id>`, with the ID the phone made (BR-13), at emergency priority. It is queued after the incident, so the backend has the incident first (API-19 refuses an alert for an incident it doesn't have). A pending alert isn't sent: nothing was tried yet. A later result of the same alert replaces one still waiting (FR-44).
  - **Urdu (CI-5, UI-6):** the text goes as Unicode SMS, in more parts. Its parts arrive as one message.
    - The Urdu SMS texts (the invite, "is safe" and both alerts) start with the user's name. A name in English letters made the phone lay the whole message out left to right. That scrambled the Urdu and showed the coordinates as "73.0479 ,33.6844", which reads as latitude and longitude swapped.
    - So the Urdu texts now carry Unicode direction marks: the name between U+2068 and U+2069, and the time and the coordinates each between U+2066 and U+2069. The ARB descriptions tell a translator to keep them. The link needs none, and stays tappable.
    - English stays without marks, so it stays in the plain SMS alphabet (160 characters a part, not 70).
  - **Date formats:** `bootstrap.dart` now loads the date formats of every language (`initializeDateFormatting` from `intl`). Flutter loads them only once a screen shows, and an alert can be written without one, for example by power-button SOS with the app closed.
  - **Seen, for later steps:**
    - **Urdu times read "11:46 p":** both `intl` and Flutter use CLDR's short Urdu markers `a`/`p`. Every Urdu time in the app shows them the same way; for the Urdu review in P3.
    - **Location prompt:** on the emulator with Wi-Fi off, E1's start-location request made Google Play services ask, over SCR-13, to turn on "Location Accuracy" (Wi-Fi scanning). "No thanks" left the start location unavailable. The SMS had already gone with the last known location. J3 (location tracking) should look at it.
  - **iOS (paused, D-034):** `SmsChannel.swift` has no `canSend` and no alert composer yet. On iOS `canSend` fails, is logged and the SMS is tried. Listed under "Paused: iOS" in CLAUDE.md §9.
- Checked:
  - 771 mobile tests pass (29 new); `flutter analyze` and `dart format` report nothing.
  - The tests cover:
    - **The SMS text:** English and Urdu with the time, coordinates and link; the direction marks in Urdu, also for the invite and "is safe"; no location; the link's form.
    - **The location:** the kept one first; the last known when there is none, without asking for a new fix; none; a failed read is logged and the SMS still goes.
    - **The sender:** the name and language of the incident's user; none for an incident not on the phone (the SMS then fails and is logged).
    - **`canSend`:** yes and no; an answer that isn't yes or no, a platform error and a missing plugin are passed on; the orchestrator tries when the phone can't tell.
    - **API-19:** the path, the body, the wire names of every status, the reason of a failed SMS, a pending alert with no attempt, times in UTC, the replace, and the incident sent first. The orchestrator queues each result, and one that can't be queued is logged without stopping the others.
    - **The wiring:** offline, the real providers send the SMS with the link, keep the alert as an SMS sent, and queue it; when the phone can't send, the alerts wait as pending.
    - **The last known location:** read in UTC; also in UTC when the phone sends a location without a time (geolocator then uses the local clock).
  - Mutations: 33 tried; 4 didn't compile. 27 of the other 29 were caught. The 2 others are now caught by new tests: a location without a time read in local time, and a pending alert's attempt count.
  - On two Android 16 emulators (owner on A, the contact B active with SOS sharing on), with A's Wi-Fi and mobile data off:
    - **English:** holding SOS sent the SMS from A 1.4 s after the start, and SCR-13 showed "Bilal Contact · SMS alert · Sent". The same text was delivered to B through the emulator console (as in F9, D-031). In B's Messages app, the link opened Google Maps at 33.684400, 73.047900, the right spot.
    - **Back online:** the incident, its location and the SMS result reached the backend (`sms`, `successful`, 1 attempt, its result recorded 1.6 s after the start).
    - **No service (airplane mode):** no SMS was tried, and SCR-13 showed "Not sent yet · Pending".
    - **Urdu profile:** the SMS went in Urdu (169 characters, so three Unicode parts); the UI stayed in the phone's English. Before the direction marks, B showed it scrambled with the coordinates reversed. After them, B showed it right to left, with the name first and the coordinates in order.
    - The test accounts and their rows, A's app data and B's test messages were deleted afterwards.
- Reason:
  - Sending at once with the best location the phone already has meets PER-4; the time in the text tells the contact how fresh it is.
  - Counting "sent" as successful matches the statuses the SRS defines and doesn't leave alerts pending forever on networks that never report delivery.
  - The direction marks are the standard way (Unicode UAX #9) to keep mixed-script text readable, and SMS apps support them.
- SRS impact:
  - FR-23: the SMS carries the newest location the phone has (kept for the emergency, or else the last one found), with its time, and never waits for a new one; "cellular service" means a ready SIM and a mobile network.
  - FR-27: a successful SMS alert means the phone's network accepted it; delivery reports aren't used.
  - CI-5: the alert text includes the time of the location; Urdu SMS use Unicode direction marks around the name, the time and the coordinates.

### D-042 · Alert retries and status (step C4)
- Date: 2026-12-09 · Step: C4 · Decided by: developer; the SCR-13 note: team
- Decision:
  - **What is retried (FR-25):** while the emergency is active, each contact selected for SOS sharing whose alert hasn't reached them yet: no alert kept for them, or one that isn't `successful`. A contact reached once, by push or SMS, is never alerted again.
  - **When (A5.8, FR-48):** `AlertRetryController` follows the emergency going on: its start, a restart with one going on, its end and sign-out.
    - The first retry comes 5 s after the start, or after the app starts with an emergency going on. Each round that leaves a contact waiting doubles the wait, up to 5 min, with no limit on rounds (`retryWait`, as for the queue).
    - When the connection comes back after being lost, the retry goes at once.
    - The retries stop once no one waits or the emergency ends.
  - **How (C1's rules, D-039):** each retry is a round like the first: one push request when online; then an SMS, one at a time and only when the phone can send, to the contacts the push didn't reach, or to all of them offline. Otherwise they keep waiting.
    - Rounds run one at a time (`AlertOrchestrator`). A retry asked for during the first round waits for it, so no contact is alerted twice.
    - An SMS tried again keeps its ID and counts the attempt (BR-13). A push tried again keeps the backend's alert ID, whose attempt count the backend raises (API-18). An SMS after a failed push, or a push after a failed SMS, takes the contact's place on the phone (D-017).
  - **Statuses (FR-27):**
    - While the emergency goes on, a failed attempt (push or SMS) is `retrying`, an SMS with its reason. An SMS shows `pending` while it goes.
    - When the emergency ends, each `retrying` alert becomes `failed`; the SMS ones are also synced (API-19).
    - An SMS whose result the phone never got (the app was closed while it went) stays `pending`, because its result isn't known, and is tried again while the emergency goes on.
    - A contact never tried keeps "Not sent yet · Pending" (D-039).
  - **No duplicates with the backend (FR-25, BR-13):** API-18 pushes to every selected contact the backend doesn't know as reached. A retry by push would therefore have pushed again to a contact the phone had already reached by SMS. So:
    - **Backend:** a contact with a successful SMS alert gets no push, and API-18 answers that SMS alert as the contact's entry. The fields don't change; the OpenAPI description says so.
    - **Phone:** before each push request, the phone sends the SMS alerts that reached their contacts (API-19), straight rather than through the queue, so the backend has them even when the queue hasn't sent them yet. If one can't be sent, no push is asked for, and the round goes on by SMS.
  - **The end (FR-1, FR-25):** "I'm safe" stops the retries at once (no SMS goes after the one being sent). The phone waits for the round under way, records the failed alerts, and only then tells the contacts the user is safe (`EmergencyService.followUpEnd`, which replaces `tellContactsSafe`). So no "needs help" reaches a contact after "is safe". The backend also refuses a push for an ended emergency (400, D-040).
  - **SCR-13 (FR-27, USE-6; the team chose a short note):** each contact's status shows as it changes. While a contact still waits after a retry, a note above the alerts says "Some contacts haven't got your alert yet. PINGO keeps trying. If you can, call them or emergency services." (1 new text in both ARB files; screen readers read it when it appears). It is FR-25's recovery instruction: with no limit on retries, an alert is marked failed only at the end.
  - **Errors:** a retry round that fails (for example, the database can't be read) is logged at ERROR and counts as waiting, so the retries go on. A connection change the phone can't read is logged and passed over (`ConnectivityMonitor.readableChanges`).
  - **iOS (paused, D-034):** on iOS each SMS retry would open the composer again; how often to ask is for when iOS resumes. Listed under "Paused: iOS" in CLAUDE.md §9.
- Checked:
  - Backend: 683 tests pass (5 new); `npm run lint` reports nothing. The tests cover API-18 with a contact reached by a successful SMS (no push, that SMS answered as the contact's entry), one whose SMS failed or is pending (pushed), and a mix of both.
  - Mobile: 811 tests pass (40 new); `flutter analyze` and `dart format` report nothing. The tests cover:
    - **The rounds:** only the contacts not reached; push then SMS by C1's rules; an SMS tried again keeps its ID and counts the attempt; a push tried again keeps the backend's ID; a push after a failed SMS, or an SMS after a failed push, is a new alert counted from one; no retry once everyone is reached; a retry during the first round waits for it; a failed round is logged and counts as waiting.
    - **The SMS sent before a push:** synced first, in the request order; when one can't be sent, no push and the round goes on by SMS.
    - **The statuses:** a failed attempt is `retrying`; at the end, `retrying` becomes `failed` (the SMS ones synced) and `pending` stays; no SMS goes after the end; the end waits for the round under way.
    - **The controller:** the first retry after 5 s, the waits doubling to 5 min, at once on reconnection (not on a first reading or while offline), stopping once no one waits, at the end, at sign-out and for a new emergency; a restart with an emergency going on; a connection that can't be read.
    - **The end:** "I'm safe" stops the alerts before the safe notice; the safe notice still goes when stopping them fails.
    - **SCR-13:** the note shows only while a contact waits after a retry, in English and Urdu, at twice the text size, and is announced.
  - Mutations: 45 tried. 43 were caught at once. 1 more is now caught by a new test (a push after a failed SMS counted as a second attempt). 1 didn't compile and was replaced by one that was caught.
  - On two Android 16 emulators (owner on A, the contact B active with SOS sharing on), with the backend running this change:
    - **Offline, then back:** in airplane mode, holding SOS showed "Bilal Contact · Not sent yet · Pending", and the note appeared after the first retry. 5 s after airplane mode went off, SCR-13 showed "Push alert · Delivered" and the note went away. The backend had one push alert for B (successful, 1 attempt) and no SMS alert, and B showed one "Sara Owner needs help" notification.
    - **"I'm safe" during the retries:** in airplane mode, SOS, the note, then "I'm safe". Back online, the backend got the ended incident with no alert, and B got only "Sara Owner is safe" (SOS contacts are told, D-035), never "needs help".
    - The test accounts and their rows, and both phones' app data, were deleted afterwards.
- Reason:
  - Retrying with C1's own rules keeps one path for every alert, so a retry never does something the first attempt wouldn't.
  - The doubling wait (A5.8, as for the queue) keeps the battery and SMS cost low in a long outage. Retrying at once on reconnection reaches the contacts as soon as a push can work.
  - With no limit on retries while the emergency goes on, marking an alert failed only at the end keeps FR-27's `retrying` honest. The note gives FR-25's recovery instruction without a new screen.
  - Sending the SMS results before a push, and the backend skipping contacts an SMS reached, stop a contact being alerted twice across the two channels (BR-13).
- SRS impact:
  - FR-25: retries every 5 s, doubling up to 5 min, with no limit while the emergency is active, and at once when the connection returns; a contact reached once by either channel isn't alerted again; the retries stop when the emergency ends, and the alerts that still failed are then marked failed; the recovery instruction is a note on SCR-13 while a contact waits.
  - FR-27: a failed attempt shows as `retrying` while the emergency is active, and `failed` once it ends; an SMS whose result the phone never got stays `pending`.
  - API-18: a contact with a successful SMS alert gets no push, and that SMS alert is returned as the contact's entry.

### D-043 · Emergency location sharing (step C5)
- Date: 2026-12-09 · Step: C5 · Decided by: team (location in the background from C5) and developer (the rest)
- Decision:
  - **When (FR-24, A5.7, SEC-6, PRV-3):** while an emergency is active, the phone records the user's location every 15 s (`AppConstants.emergencyLocationInterval`) after the reading at its start (E1), and queues each reading for the backend (API-13, emergency priority). There SCR-20 shows the newest one (API-21, read every 15 s).
    - Readings run one at a time; a tick while one is under way starts none.
    - A safety check waiting for an answer is not an emergency: nothing is recorded until help is requested or the check escalates.
    - After a restart with an emergency going on, the first reading comes 15 s after the app starts.
  - **One reading (FR-24, FR-36, UC-08 E1, UC-11 E1):** the phone's location now, with 10 s to find it (`emergencyLocationTimeLimit`, which replaces E1's `startLocationTimeLimit`). When it finds none in time:
    - the last location the phone found (its last known) is kept and shared with the time it was taken, if it is newer than every location kept for the emergency, so the contacts see when it was recorded;
    - and the location is recorded as unavailable, **once** until a location is found again, so SCR-13 says "Location unavailable" without a new row every 15 s. The backend already leaves unavailable readings out of API-21, so the contacts keep the last known location and its time.
  - **The end (SEC-6, PRV-3):** "I'm safe" stops the readings at once. The phone keeps a reading only while its emergency hasn't ended, checked in the same database transaction as the save (`IncidentStore.saveLocation` returns whether it kept it), and queues only what it kept. A reading under way when the emergency ends is dropped. Readings kept before the end may still reach the backend after it, when the phone was offline; the contacts no longer see them (API-21 lists only active emergencies).
  - **In the background (team: from C5; ADR-13, A3.13):** while an emergency is active, a second small Kotlin foreground service, `LocationService`, of type `location`, keeps the app's process and Dart code running with the app in the background or closed and the phone locked. Without it Android 14 and later freeze the app (D-036).
    - It is separate from `PowerButtonService`, so turning power-button SOS off never stops the sharing. J3 can reuse it for journeys.
    - Dart starts it when an emergency starts, or goes on after a restart, and stops it when the emergency ends, at sign-out, and at start-up when no emergency is going on (`EmergencyLocationSharing`, through `BackgroundLocation` in `lib/core/platform/`).
    - It starts only when Android allows it: location allowed, and from the background "Allow all the time" (onboarding asks for both, FR-50). Otherwise the refusal is logged at ERROR, and the location is still shared while the app runs.
    - `BootReceiver` (renamed from `PowerButtonBootReceiver`) starts it again after a restart or an update while the emergency goes on, so the sharing resumes before the app is opened; it starts the Dart app.
    - **The notification (FR-3):** Android requires one. It is silent (low importance) and says nothing of an emergency: "PINGO is running · Tap to open the app.", on its own "Background activity" channel. So a discreet emergency stays discreet, and someone who sees the phone learns as little as possible. Tapping it opens the app.
    - The two services share their notification code and texts (`OngoingNotice` in Dart and Kotlin, which replaces `PowerButtonNotice`; the saved keys are unchanged, so a switch already on stays on). The texts shown without a screen come from one provider, `appTextsProvider`.
  - **iOS (paused, D-034):** `BackgroundLocation.isAvailable` is false on iOS, so there the location is shared only while the app runs. Location in the background on iOS ("Always" location and the location background mode) is for when iOS resumes; listed under "Paused: iOS" in CLAUDE.md §9.
  - **Texts:** 4 new messages in both ARB files (the notification and its channel). The Urdu wording is reviewed in P3.
- Checked:
  - Mobile: 841 tests pass (30 new); `flutter analyze` and `dart format` report nothing; the debug APK builds. The tests cover:
    - **A reading:** the location now with its time limit; the last known one when it is newer than any kept, with its own time, and "unavailable" once; no repeat of an unavailable or an older last known; a newer last known shared; nothing kept or sent when the emergency ended during the reading (also on the last-known path); a reading the phone can't keep is logged.
    - **The store:** a location kept only while its emergency goes on, none for an unknown emergency, the newest reading and the newest known one.
    - **The sharing:** background location started with the neutral notice when an emergency starts; a reading every 15 s after the start, one at a time; at the end, no reading, background location stopped and a reading under way dropped; after a restart; stopped at start-up with no emergency; a refusal logged with the sharing going on; nothing asked on iOS; nothing during a safety check, and sharing once help is requested; a discreet emergency shared, showing it starting nothing more; the 15 s interval and the shorter time limit.
    - **The platform code:** Android only, the methods and notice arguments, refusals and a missing plugin; the Kotlin channel, its registration, the shared notice's argument names, the manifest's service, type and permission, and the boot receiver for both services.
    - **The notice:** says nothing of an emergency or a location, and follows the chosen language.
  - Mutations: 28 tried; 27 caught at once, 1 more (available everywhere but iOS) after the platform test also checked a third platform.
  - On two Android 16 emulators (owner on A, the contact B active with SOS sharing on), with the backend running:
    - **Holding SOS:** SCR-13 showed "Updated 5:37 PM", and `LocationService` ran in the foreground with type `location`. The backend got a reading at the start and then one every 15 s. B's "Emergency alert received" showed the location, and 15 s after A's position changed it showed the new one.
    - **Background, locked, asleep:** after Home and the power button, readings kept coming every 15 s for over 2 minutes, with two moves, and B followed each one.
    - **App swiped away from recents:** the app's screen and task were gone, its process kept running through the service, and the readings went on with a new move.
    - **The notification:** "PINGO is running · Tap to open the app." in the Silent section of the shade.
    - **Location turned off:** in one minute the backend got one "unavailable" reading and no more. B kept the last location and "Recorded 5:42 PM". Turned back on, readings resumed. Opening the app then showed Google's "Location Accuracy" dialog once (this emulator has Location Accuracy off, as in D-033); after "No thanks" it didn't come back.
    - **"I'm safe":** no reading after the end time (the last one 13 s before it), the service and its notification gone, and B showed "This emergency has ended".
    - **Power-button SOS with the app closed:** with power-button SOS on and A on its home screen, three presses started a `hardware` emergency with the screen off. `LocationService` started from the background, and readings came every 15 s.
    - **Restart during that emergency:** after `adb reboot`, without the app being opened, both services came back, the Dart app ran with no screen, and readings resumed every 15 s at a new position (the first about 25 s after the app started, while GPS started up). Opening the app showed SCR-13 "Updated 5:51 PM". "I'm safe" left no reading after the end; turning power-button SOS off left neither service running.
    - The backend logged no warnings or errors. The test accounts and their rows, and both phones' app data, were deleted afterwards.
- Reason:
  - Recording on the phone first and syncing through the queue keeps every reading offline (FR-37, FR-44); the backend's newest reading is what the contacts see, so no new API is needed.
  - Sharing the last known location with its own time, and recording "unavailable" only once, give the contacts the best location there is and tell them how old it is (UC-08 E1), without filling the incident with repeated rows.
  - Checking the emergency in the same transaction as the save is what makes "nothing after the end" hold even for a reading that was already under way (SEC-6, PRV-3).
  - A person in danger usually has the phone in a pocket: without the foreground service, Android stops the app within seconds of leaving it, and the contacts would see the location stop. A separate service keeps power-button SOS and the emergency independent, and a neutral notification keeps a discreet SOS discreet (FR-3).
- SRS impact:
  - FR-24: the location is shared every 15 s during an emergency (A5.7); when the phone can't find it in time, the last known location is shared with the time it was taken, if newer than what was shared.
  - FR-36, UC-11 E1: the location is recorded as unavailable once until one is found again, not at every attempt.
  - ADR-13, HI-1: the foreground location service also runs during an emergency (not only journeys), with a silent notification that doesn't mention the emergency; it restarts after a phone restart while the emergency goes on.
  - SEC-6, PRV-3: no reading is recorded or kept after the emergency ends, including one under way.
  - For D4 (release): Google Play asks for a declaration of the `location` foreground service.

### D-044 · Map and destination (step J1)
- Date: 2026-12-09 · Step: J1 · Decided by: team (mapbox_maps_flutter 3.36.1, B-3 = (a), the public token only) and developer (the rest)
- Decision:
  - **Mapbox version (team, A1.1):** mapbox_maps_flutter **3.36.1**, with its three parts (`_mobile`, `_platform_interface`, `_web`) pinned to the same release. 3.33.x to 3.35.x load Kotlin's Gradle plugin 1.8.22, which doesn't build with Flutter 3.50.2's built-in Kotlin; 3.33.0 also accepts newer parts, which don't compile with it. `turf` comes with the plugin, so nothing new is added.
  - **Public token only (team):** the Android build needs no secret token and no Maven credentials: Mapbox's releases Maven repository downloads without them (checked: the Maps SDK 11.36.1 downloaded, no 401 or 403). The app has only the public token (`pk.`), from `MAPBOX_ACCESS_TOKEN` in the git-ignored `env/dev.json`; `AppConfig` refuses any other token, so a secret one can't end up in the app. `bootstrap.dart` gives it to Mapbox at start-up.
  - **Destination search (B-3 = (a), FR-13, UC-05):** Mapbox's Search Box API (forward search), which finds named places as well as addresses, with their coordinates, in one request.
    - It searches once the user stops typing for 400 ms (`destinationSearchPause`), or at once on the keyboard's search key; text shorter than 3 letters (`destinationSearchMinLength`) isn't searched, and an answer to an older search is dropped.
    - Up to 5 places (`destinationSearchResults`), in the app's language, near the phone's last known location (never waiting for a new one).
    - It has its own HTTP client, so the user's ID token never goes to Mapbox.
    - The user is told what to do: no place found ("Check the name, or try a nearby place", FR-13), offline ("Connect to the internet", USE-6), or the service answering with an error ("Try again in a few minutes"; logged at ERROR, as it means the app is set up wrongly).
  - **SCR-10 Start journey (FR-13), from the Figma frame "10. Start journey"** (read from the team's screenshots, as the Figma connection had reached its plan's limit): the search field with a clear button (`AppTextField.onClear`, shared), the places found as a list, and the map below. Choosing a place puts its name in the field and the destination on the map; typing again drops it. The route on the map, its distance and arrival time, the note that it is kept on the phone, and Start monitoring come with J2's Directions call (`TODO(J2)`).
  - **The map (SI-3):** Mapbox's light style, close to the Figma's grey map, with rounded corners. It can't be moved by hand (the screen scrolls instead), and has no scale bar or compass; Mapbox's logo and attribution stay, as its terms require.
    - Markers as in the Figma: the user, a black dot with a white ring and a grey halo; the destination, a hollow black ring; a shared location, a black pin with a grey halo.
    - SCR-10 shows the phone's last known location at once, then its location now (10 s, `mapLocationTimeLimit`).
    - The app frames the markers itself (`MapCamera.framing`, Web Mercator): one marker close up (zoom 15, `mapZoom`), several together 40 points inside the edges and never closer than one alone. On the emulator, Mapbox's own `viewport` sometimes missed a map's first camera (the map showed New York); setting the camera once the map exists fixed it.
    - The map is reached only through `mapViewProvider` in `lib/core/platform/`: Mapbox in the app, a fake in widget tests, which can't show a native map. Screen readers read a label for it.
  - **SCR-13 and SCR-20 (FR-24):** the owner's location card on SCR-13 shows a small map (108 points high) with the location shared, once one is known. The contact's SCR-20 shows the map (248 points) above the latest location, and it follows each new location.
  - **Texts:** 8 new messages in both ARB files (the search field, its clear button, the three search notes, "Searching…", and the two map labels). The Urdu wording is reviewed in P3.
- Checked:
  - Mobile: 907 tests pass (66 new); `flutter analyze` and `dart format` report nothing; the debug APK builds. The tests cover:
    - **The token:** read from the config; anything but a public token refused (empty, `pk.` alone, a secret `sk.` token, any other text).
    - **The search:** the request (path, text, limit, language, proximity as longitude then latitude, the public token, no ID token); the places read from the answer, without the address when there is none, a place without a name or coordinates left out; an unexpected answer, an error answer and no connection; short text not searched, the text trimmed, the last known location used, a refusal logged.
    - **SCR-10:** the user's location at once and then now, also after a search or a choice, and none after the screen closed; the pause (cancelled when the screen closes), the search key, short and 3-letter text, an older answer dropped, choosing and clearing, typing again; the notes, without an empty list; a place without an address; the field filled and the keyboard closed on choosing; the map's scene and its size; the same map kept while places and notes come and go; a small phone at twice the text size; Urdu, right to left.
    - **The framing:** none, one and several markers, Web Mercator, the narrower fit, the zoom limit, a side shorter than the padding, never below zoom 0.
    - **SCR-13 and SCR-20:** the map with the shared location, and none without one; the clear button's size and Urdu tooltip; the map's label and size.
  - Mutations: 60 tried; 45 caught at once, 14 more after new or stronger tests (the framing at exactly twice the padding; trimmed and 3-letter text; the pause cancelled when the screen closes; a location arriving after a search, a choice or the screen closing; the search key; the field filled and the keyboard closed on choosing; no empty list; a place without an address; the map sizes), and 1 settled by simplifying the code: the search reports "unavailable" whenever Mapbox answered, as Dio attaches an answer only then.
  - On two Android 16 emulators (owner on A near Air University, the contact B), with the backend running:
    - **SCR-10:** the map loaded with the public token and showed A's location. "Air University" found "Air University, Islamabad Capital Territory, Pakistan"; choosing it showed both markers framed together. The clear button emptied the field and showed A alone again. A made-up name showed "No places found…"; with Wi-Fi and mobile data off, "You're offline…".
    - **SCR-13:** holding SOS showed the location card with the map and the pin (108 points high).
    - **SCR-20:** with B's app open, the alert opened "Sara Owner needs help" with the map and the latest location; after A moved, the map and the coordinates followed within 30 s; "I'm safe" showed the emergency ended.
    - Only one native map was made for SCR-10 while searching and choosing. Neither phone logged a map or search error, and the backend logged no warnings or errors. The test accounts and their rows, and both phones' app data, were deleted afterwards.
- Reason:
  - Mapbox stays the only map provider (ADR-9), and the Search Box API finds the named places people travel to (a university, a market) with their coordinates, which a plain address search can miss.
  - A public token is safe in an app by design; keeping secret tokens out of the app and the build removes a key that could leak.
  - Framing the camera in the app gives the same view every time, whatever the order in which Mapbox reports the map ready, and can be tested.
- SRS impact:
  - SI-3, 5.2 and the external interfaces table: add Mapbox's Search Box API (forward search) for the destination search (B-3 = (a)), and pin mapbox_maps_flutter 3.36.1 (A1.1).
  - FR-13: the destination is found by name or address; when none is found, the user is told to check the name or try a nearby place.
  - SCR-13: the location card also shows the shared location on a small map.

### D-045 · Route at journey start (step J2)
- Date: 2026-12-09 · Step: J2 · Decided by: developer (within FR-13, FR-17, ADR-9 and the Figma frame "10. Start journey")
- Decision:
  - **The route (FR-13, ADR-9, SRS 5.2):** Mapbox's Directions API, driving profile only, with the app's public token and the place search's own HTTP client (`createMapboxDio`), so the user's ID token never goes to Mapbox. It asks for the full path (`overview=full`) in `polyline6`.
  - **When it is asked for:** once a destination is chosen, so SCR-10 can show the route, its distance and travel time, as in the Figma. **Start monitoring asks again** and starts the journey with that answer: FR-13 says the route is obtained when the user starts monitoring, so going offline after choosing still stops the start, and the journey keeps the route as it is at its start. This costs one more Directions request per journey.
  - **Kept on the phone (SRS 4.4 Journey):** `plannedRoute` holds the route exactly as Mapbox sent it (`polyline6` text, 6 decimal places), decoded on the phone by `decodePolyline6` (`lib/core/geo/`), with no new dependency. `expectedArrivalAt` is the start plus Mapbox's travel time (FR-17), both in UTC. The route's distance and travel time aren't columns of 4.4 Journey; J4 works them out again from the route. Nothing is synced yet (J5 syncs the summary only, never the route).
  - **From where:** the user's location shown on the map, or found now (10 s, `mapLocationTimeLimit`) when none is known yet.
  - **When there is no route (FR-13, USE-6), the journey doesn't start and SCR-10 says what to do;** Start monitoring stays available and tries again:
    - no connection: "You're offline. Connect to the internet to get the route, then try again.";
    - no location: "Your location isn't known yet. Turn on location, then try again.";
    - no road to the place, or too far to drive (Mapbox answers 422 "InvalidInput", or no routes): "There's no driving route to this place. Choose another destination.";
    - any other error answer, or an answer the app can't read (also a broken path): "The route service isn't working right now. Try again in a few minutes.", logged at ERROR, as it means the app is set up wrongly.
  - **One journey at a time:** while one is active, no other starts (the service checks the phone's database), and Start monitoring can't be pressed again while a journey starts. With a journey already active, Start monitoring starts nothing and goes to it. Typing again, clearing the field or leaving the screen while it starts starts nothing.
  - **After the start:** the app goes to Home for now; J5 opens SCR-11 Active journey instead (`TODO(J5)`) and fills Home's journey card.
  - **SCR-10 (Figma frame 10):** the route as a black line (4 points wide, round joins) under the markers, framed with them; a card with "Driving route" and the distance (whole metres under 1 km, else km to one decimal place) and, at its end, "Arrival" and the drive's time (minutes rounded up; hours and minutes from an hour), as the Figma shows ("25 min"; the arrival clock time comes on SCR-11); the grey note that the route is kept on the phone; and the black Start monitoring button with a play icon, grey until a destination is chosen and while the route is found or the journey starts. Screen readers read the card as one item and each status note when it appears.
  - **Texts:** 14 new messages in both ARB files (the card's labels, the note, the button, the five route notes, and the distance and travel-time formats); the map's label now mentions the route. The Urdu wording is reviewed in P3.
- Checked:
  - Mobile: 986 tests pass (79 new); `flutter analyze` and `dart format` report nothing; the debug APK builds. The tests cover:
    - **`polyline6`:** Google's example path at 6 decimal places, an empty path, a path cut short, a point without its longitude (also a lone last value), characters just outside the format, the lowest and highest characters; places and routes equal only with the same values.
    - **The Directions request:** the path (driving, longitude before latitude, from then to), `polyline6`, the full path, the public token and no ID token; the first route read (path, metres, seconds, whole numbers too); no routes and 422 as no route; 401, 403, 429 and 500 as unavailable; answers missing the path, distance or time, a broken path or a path of the wrong kind; no connection.
    - **The service and the store:** the route asked for from the user to the destination; a refused route logged, the user's own failures not; the journey kept active with its route and arrival time, in UTC; no second journey, another user's journey not counted, an ended one not counted; nothing while signed out.
    - **SCR-10:** the route shown when a destination is chosen; each failure note; the location found now when none was known, and a location arriving later keeping the route and the start under way; the route dropped on typing again, clearing, or choosing another place, and after the screen closed, and none asked for once it closed; Start monitoring taking the route again and starting the journey; offline at the start; trying again after a failure; no start without a destination or while the route is found; a second press while starting; typing again or leaving while starting; a journey already active; the card's texts, its reading as one item, and its end alignment, also for a wrapped line; the same map kept when the route comes; a small phone at twice the text size; Urdu. In the whole app, Start monitoring keeps the journey and opens Home.
  - Mutations: 75 tried; 64 caught at once, 8 more after new or stronger tests (a lone last value and a character just above the format in a path; places and routes differing in one value; a location arriving after the route was found or once the screen closed; the card's text alignment), 1 settled by simpler code (Start monitoring no longer takes a new request number, as anything that changes the destination already takes one), and 2 written wrongly and caught once fixed.
  - On an Android 16 emulator (a test account near G-9/4, Islamabad), with the backend running:
    - "Air University" showed the route along 9th Avenue (4.6 km, 10 min; Mapbox's path of 99 points never strays more than 164 m from the straight line, so it looks straight), and "Faisal Mosque" a route with its turns (7.4 km, 17 min), framed with both markers, with the card and the note as in the Figma.
    - In airplane mode, Start monitoring showed "You're offline. Connect to the internet to get the route, then try again.", dropped the route and stayed on SCR-10.
    - Back online, Start monitoring opened Home. Turning off the contacts permission then didn't block the app, which happens only while a journey or an emergency is active (FR-50): the journey was kept in the encrypted database.
    - The test account and its rows, and the phone's app data, were deleted afterwards.
- Reason:
  - FR-13 asks for the route at the moment monitoring starts, and the Figma shows the route before it starts; asking twice gives both, and an offline start never begins a journey with a route the user didn't get at its start.
  - Keeping Mapbox's own `polyline6` text keeps every point Mapbox sent, takes little space, and needs no new package to read.
- SRS impact:
  - FR-13: the route is shown once the destination is chosen, and obtained again when the user starts monitoring; list the messages when there is no route (offline, no location, no road, service failing).
  - 4.4 Journey: `plannedRoute` is the route in Mapbox's `polyline6` format; `expectedArrivalAt` is the start time plus the route's travel time.
  - 5.1 Algorithms: decoding the stored route (`polyline6`), for J4's deviation and ETA.
  - SCR-10: the route card shows the distance and the drive's time.

### D-046 · Location tracking during a journey (step J3)
- Date: 2026-12-10 · Step: J3 · Decided by: developer (within FR-15, FR-20, PER-2, ADR-13, UI-5 and DECISIONS A3.13, A5.6, D-043)
- Decision:
  - **When (FR-15, A5.6, PER-2):** while a journey is active, the phone reads the user's location when it starts and then every 15 s (`AppConstants.journeyLocationInterval`; PER-2 allows at most 30 s), one reading at a time; a tick while one is under way starts none.
  - **One reading (FR-15, UC-06 E1):** the location now, with 10 s to find it (`journeyLocationTimeLimit`). Unlike an emergency (D-043), there is no fallback to the last known location, as a journey point must be where the user is now.
    - When the phone finds none in time, nothing is kept, and the next reading tries again, so tracking resumes by itself when the location returns.
    - **An invalid reading is not used (FR-15):** a reading the phone doesn't report as valid (a latitude past ±90°, a longitude past ±180°, a coordinate or accuracy that isn't a number, or an accuracy of 0 or less, which is how Android reports an unknown one) is skipped (`LocationFix.isValid`).
    - A reading that fails to be kept is logged at ERROR, and the journey goes on (BR-14).
  - **Kept on the phone only (FR-20, §4 item 6):** each point is a `JourneyLocations` row in the encrypted database, never synced. It is kept only while its journey is still active, checked in the same transaction as the save, so a reading under way when the journey ends keeps nothing. F4's clean-up deletes the trail 30 days after the journey ends.
  - **Which journey (FR-20, UC-06 E3):** the signed-in user's active journey, read from the phone's database and read again on every write to the journeys (drift's table updates; `activeJourneyProvider`). So the tracking starts when SCR-10 starts a journey, stops when one ends (J5), and resumes after the app or the phone restarts: start-up restores the journey before the tracking starts, as for an emergency. Signing out stops the tracking and leaves the journey on the phone; the next sign-in tracks it again.
  - **In the background (ADR-13, A3.13, UI-5):** the same Kotlin `LocationService` as an emergency (D-043, type `location`) runs while a journey is active, so the app keeps running with the app in the background or closed and the phone locked. `BootReceiver` starts it again after a restart. One service serves both:
    - a new `BackgroundLocationKeeper` (`lib/core/platform/`) holds what needs it (the emergency, the journey) and keeps the service on while anything does, so an emergency ending during a journey never stops the journey's tracking, nor the other way round;
    - needs told at the same moment are settled together, so the app starting with a journey doesn't stop and start the service again, and the first settling also stops a service left on when nothing needs it.
    - **The notification:** the same silent, neutral "PINGO is running · Tap to open the app." as an emergency, on the "Background activity" channel. UI-5 asks for an ongoing notification during a journey but doesn't say what it says; one neutral text keeps an emergency during a journey discreet (FR-3), and one notification shows for both. *If the team prefers a journey-specific text, it is one more message in the ARB files.*
    - It also keeps a safety check on time during a journey: the app isn't frozen in the background, so the check's timer escalates when it should (D-036).
  - **Not in J3:** telling the user when location permission is turned off during a journey (FR-15, UC-06 E4) is shown on SCR-11 Active journey in J5 (`TODO(J5)`); until then the journey goes on, the readings find no location, and the app is blocked once it ends (F7). Deviation, arrival time and delay (J4) read this trail.
  - **Checking PER-2 on a phone:** a debug-only screen, `--route /dev/journey` (`lib/dev/`), shows how many points the journey going on has kept, the largest gap between two, how many gaps are over 30 s, and the times of the newest ones. It is left out of release builds and English only, like `/dev/safety-check`.
  - **iOS (paused, D-034):** `BackgroundLocation.isAvailable` is false on iOS, so there the journey is tracked only while the app runs; "Always" location and the location background mode are for when iOS resumes.
- Checked:
  - Mobile: 1,041 tests pass (55 new); `flutter analyze` and `dart format` report nothing; the debug APK builds. The tests cover:
    - **The keeper:** on with the first need, with the notification in the language of that moment; on while the journey or the emergency needs it and off once neither does, whichever ends first; needs told at the same moment settled together; stopped at start-up when nothing needs it; a need told again changing nothing; a refused start logged and tried again at the next need; a refused stop logged; nothing asked on iOS.
    - **A reading:** kept with its place, accuracy and time, with the 10 s limit; nothing kept without a location, with an invalid one, or once the journey ended; a reading that can't be kept logged; 15 s between readings, the shorter limit.
    - **Validity:** a place on Earth with a known accuracy valid, also at ±90° and ±180°; a latitude or longitude past its range or not a number, and an accuracy of 0, negative, not a number or endless, not valid.
    - **The store and the service:** the user's active journey (not another user's, not an ended one); each write to the journeys told; a point kept only for the active journey; the journey going on read from the phone, none while signed out; read again after each change, in order, and a failed read logged and read again at the next change.
    - **The tracking:** a reading at once when a journey starts, with background location on and the neutral notification; one every 15 s after; one at a time; nothing kept while the phone finds no location, then resuming; after a restart; at the end, no reading, background location off and a reading under way keeping nothing; stopped at start-up with no journey; sign-out stopping it and the next sign-in tracking the journey again; no reading after the app closes, and a journey read after it closed dropped; an emergency ending during the journey leaving the journey's background location on, and a journey ending during an emergency leaving the emergency's; on iOS, tracking while the app runs; no second tracking when another journey row changes. In the whole app, the debug trail screen shows the first point as soon as a journey starts.
    - **The debug screen:** the points, the largest gap, the gaps over 30 s (exactly 30 s allowed) and the newest 8; no journey.
  - Mutations: 59 tried; 53 caught at once, 1 more after a new test (a journey read after the app closed), 1 caught by the tracking tests (the first run had run only the service's tests against it), 1 caught once written to match the formatted code, 2 settled by simpler code (the tracker's guard against the same journey twice and the controller's check of the sign-in stage, both redundant: Riverpod only tells of a changed journey, and no journey goes on while signed out), and 1 equivalent (reading the notification text twice).
  - On an Android 16 emulator (a test account near G-9/4, Islamabad), with the backend running; a journey to Air University (4.6 km), with the GPS moved along Mapbox's route every 3 s:
    - **15 minutes with the screen off:** after Start monitoring, Home, the battery unplugged and the screen off. `LocationService` ran in the foreground with "PINGO is running · Tap to open the app.". `/dev/journey` then showed 62 points from 17:58:09 to 18:13:24, the largest gap 15 s, none over 30 s. (A first run the evening before had kept 30 points 15 s apart with the screen off, until the computer shut down after 7 minutes.)
    - **A safety check with another app in front:** `/dev/safety-check` during the journey, then the Settings app opened in front. The check started at 13:14:24 UTC and, with no answer, the emergency started at 13:15:24 (trigger `safety_check`, outcome `no_response`): 60 s later, on time.
    - **"I'm safe" during the journey:** the emergency ended, `LocationService` kept running for the journey, and points went on every 15 s. Across the whole journey, with two app restarts and the emergency, the largest gap was 19 s.
    - **Restarting the phone:** with the journey active, after `adb reboot` and without the app being opened, `LocationService` was back 21 s after the boot and points were kept every 15 s. On the first boot after the computer's shutdown, the emulator was overloaded ("System UI isn't responding"): the service came back, but no point was kept until the app was opened; once open, points came every 15 s. The real-phone check includes a restart.
    - The backend logged no warnings or errors. The test account and its rows, and the phone's app data, were deleted afterwards.
- Reason:
  - One service for both needs keeps one notification on the phone, and the keeper makes sure ending one never takes the location away from the other.
  - Reading the journey from the database, not from SCR-10, means a journey started before a restart, or by any later screen, is tracked the same way.
  - Skipping a reading without a fix, rather than storing the last known location, keeps the trail true to where the user was, which J4's deviation check needs.
- SRS impact:
  - FR-15: an invalid reading is one with coordinates outside their ranges, or an unknown accuracy; the interval is 15 s (A5.6).
  - FR-15, UI-5, ADR-13: one ongoing notification, "PINGO is running · Tap to open the app.", serves journeys and emergencies; it doesn't mention either.
  - FR-20, UC-06 E3: a journey active when the app or the phone restarts goes on being tracked.
  - PER-2: measured with the debug trail screen on a simulated 15-minute journey.

### D-047 · Deviation, arrival time and delay detection (step J4)
- Date: 2026-12-10 · Step: J4 · Decided by: developer (within FR-16 to FR-19, BR-1 to BR-4, PER-3, UC-06 and DECISIONS A5.2, A5.3, A5.5, D-036, D-046)
- Decision:
  - **When (UC-06 steps 3 to 8, PER-3):** after each of J3's readings, at once, the journey is checked against the route kept at its start (`JourneyMonitor`, held by the tracking). It needs no internet: the route, the times and the user's thresholds are on the phone (ADR-9, FR-16's acceptance criteria).
  - **Distance to the route (FR-16):** the shortest distance from the place to the route's path (Mapbox's `polyline6`, D-045), stretch by stretch (`RouteLine` in `lib/core/geo/`). Each stretch is measured on a flat map in metres centred on the place; over a stretch of road this is within a metre of the distance on the Earth, which the tests check against distances worked out on the sphere. The same measure gives how far along the route the nearest point is.
  - **Route deviation (FR-16, BR-3, A5.2, A5.5):** a place farther from the route than the user's deviation threshold (A5.2, 100 m by default; a place exactly at it is on the route) for **3 readings in a row** (`AppConstants.deviationConfirmationReadings`). A reading back within the threshold starts the count again, so a single reading, as when GPS jumps, never counts. A reading without a place counts neither way (UC-06 E1).
    - **One safety check per time off the route:** staying off the route starts no second check; coming back within the threshold and leaving again does.
  - **Arrival time (FR-17):** now, plus the time the rest of the route takes at the pace planned at the start: the route's travel time × the distance left along the route ÷ its length. With no new place, it is worked out from the last one, so a user who stops grows later as the clock goes on. The planned route is the only route information, as Mapbox isn't asked again during the journey (FR-17's error condition, UC-06 5a).
    - **What is kept:** the Journeys row keeps `expectedArrivalAt` as planned at the start (start + travel time, D-045), the baseline the delay is measured against. The current arrival time is kept in memory only, given after each reading as `JourneyProgress` (on the route or not, the distance left, the arrival time) for SCR-11 in J5 (`journeyProgressProvider`).
  - **Significant delay (FR-18, BR-4, A5.3):** the current arrival time is later than the planned one by more than the user's delay threshold (10 min by default; exactly the threshold isn't beyond it). It is checked after every reading, also one without a location, and starts **one safety check per journey**. It is never checked within the deviation threshold of the destination, so a user who arrived late isn't asked while J5's End journey isn't pressed.
  - **Unavailable (UC-06 E2, FR-18):** a route that can't be measured (fewer than two points, or no length) leaves all three unavailable, and a planned travel time of zero leaves the arrival time and the delay unavailable; nothing is asked then.
  - **The safety check (FR-19, BR-1):** an anomaly calls `EmergencyController.startSafetyCheck` (E3, D-036) with reason `route_deviation` or `journey_delay` and the journey's ID, never an emergency. A deviation found at the same reading as a delay comes first; the delay follows at the next reading. As in E3, nothing starts while an emergency or another check is going on, and the anomaly counts as handled. A check that fails to start is logged, and the journey goes on (BR-14).
  - **The journey's summary reaches the backend at its start (API-10, API-11):** the backend refuses a RiskEvent whose journey it doesn't have yet (`JOURNEY_NOT_SYNCED`, B6), so starting a journey now queues its summary (destination, start time, `active`; never the route or the trail, §4 item 6) as `journey:<id>`, normal priority. The queue keeps the order, so the journey always reaches the backend before the safety checks that name it. J5 sends it again when it ends, with its end time; the newer summary replaces an unsent one (BR-13).
  - **After a restart (FR-20, UC-06 E3):** the monitoring goes on from what the phone kept, with no new table or column: the safety checks the journey already started (its RiskEvents rows) and its trail.
    - A delay already asked for the journey isn't asked again.
    - A deviation already asked isn't asked again while the user stays off the route: the places kept since that check are counted again, and one back within the threshold lets the next deviation be asked.
    - Without a deviation check, the newest 3 places are counted again, so readings off the route just before the restart still count towards a deviation.
    - Each reading waits until this is read from the phone before it keeps its own place, so the reading at the start is never counted twice.
    - *Found on the emulator:* the first build kept this in memory only. After a restart during the check, the delay was asked a second time, and with no answer it escalated to an emergency.
  - **Thresholds:** read from the user's preferences on the phone when the journey's monitoring starts; a change in P2's settings applies from the next journey or restart.
  - **The tests' route:** the shared test route (`testRoute`) now runs through Islamabad from the test location; its path used to be Google's example polyline in the Atlantic, which would have put every tracking test off the route.
  - **Checking it on a phone:** `/dev/journey` (D-046) also shows, after each reading, whether the user is on the route, the distance left and the expected arrival time.
- Checked:
  - Mobile: 1,119 tests pass (78 new); `flutter analyze` and `dart format` report nothing; the debug APK builds. The tests cover:
    - **The geometry, with recorded GPS traces:** the route's length; a place beside a stretch, on either side, beside the second stretch, outside a bend, before the start and at the destination, each within a metre of the distance on the sphere; a trace along the route staying within 5 m; a trace leaving it measured reading by reading; a repeated point; routes of no point, one point and the same point twice not usable.
    - **The monitor:** a recorded trace leaving the route a deviation at its third reading beyond the threshold and only then; a trace on the route, and one with a 398 m GPS jump, never one; the count starting again after a reading back; the user's threshold, and a place exactly at it; a reading without a place; no second check while off the route, and one more after coming back; on or off the route shown; the arrival time before the first place, from progress, at the destination, moving on with the clock without a place, from the trail after a restart, in UTC; a delay after 10 minutes stuck near the start and not at 9 or at exactly 10, the user's threshold, once per journey, without a location, never at or near the destination, after a deviation of the same reading; a route without length or planned time, also after a restart; after a restart, a deviation already asked not asked again (with or without places since), a place back on the route since letting the next one be asked, readings off the route before the restart counting, three not yet asked asked at the next, and a delay already asked not asked again.
    - **The store, the service and the queue:** the route, times and thresholds read back with the newest place on the trail; the newest 3 places before any check, oldest first; the checks the journey already started and the places since its last deviation check (none when none was kept since, and not the one that confirmed it); the checks and places of another journey, or checks of none, not counting; none for an ended or other journey; whether a point was kept; the summary queued at the start (also when that fails, logged), in UTC, as `journey:<id>`, one per journey, ahead of a safety check that names it.
    - **The tracking (in the app's providers):** a simulated off-route trace starts exactly one safety check, `route_deviation`, with the journey's ID, synced, and no emergency; found at the reading that confirms it; a trace with a GPS jump starts none; a user held up 11 minutes gets a `journey_delay` check; during an emergency no check starts; the progress shown after each reading and cleared at the end; a reading under way when the journey ends checks nothing; a check that can't start logged; a reading under way when the app closes checking nothing; a journey started off the route counting its first reading once; after a restart, a delay already asked not asked again, and a deviation already asked not asked again while off the route, but asked again after coming back and leaving again.
  - Mutations: 84 tried; 77 caught at once, 5 more after new tests (a route without points after a restart, a reading under way when the app closes, the delay asked read apart from the deviation, the point that confirmed a deviation not counted again, another journey's places), 1 settled by simpler code (`RouteLine.isUsable`: a path with length always has two points; both mutants of the new code caught) and 1 equivalent (the share along a stretch of no length, where both ends are the same point).
  - On an Android 16 emulator, with the backend running, a test account with A5.3's smallest delay threshold (5 min), and a journey to Air University (Mapbox: 4.6 km, 10 min):
    - **The start (API-10):** the journey's summary was on the backend at once (`active`, no end time), and `/dev/journey` showed "On the route: yes", 4,557 m left and the arrival time.
    - **Route deviation, with the app in the background:** with Home in front, the GPS moved to a place 300 m from every part of the route at 14:15:58 UTC; the safety check started at 14:16:30, at the third reading beyond the threshold, with the notification "Are you safe? You've left your planned route." and SCR-12 giving that reason. Its RiskEvent reached the backend with the journey (`route_deviation`), then `safe` after "I'm safe".
    - **One check per time off the route, and the delay:** staying 300 m off the route for 4 more minutes started no second deviation check. The delay check started at 14:20:30, 5 min 15 s after the start, as the arrival time passed the planned one by 5 minutes ("Your journey is taking longer than expected.").
    - **Found and fixed: a restart asked again.** The first build kept "already asked" in memory: when the app restarted right after "I'm safe" on the delay check, the delay was asked again at the first reading, and with no answer it escalated to an emergency (`no_response`). The fix above reads what was asked from the phone.
    - **The fixed build, a new journey:** the deviation was asked at the third reading off the route (14:30:54), answered safe; the app was then closed and opened again while still off the route: `/dev/journey` showed "On the route: no, deviation", and no deviation check came in the next 4 minutes. The delay check came at 14:35:20, answered safe; after another restart, nothing more was asked in over 3 minutes. 22 points were kept, 15 s apart at most. Back on the route, `/dev/journey` showed "On the route: yes".
    - The backend logged no warnings or errors. The test account and its rows, and the phone's app data, were deleted afterwards.
- Reason:
  - Three readings in a row (45 s at A5.6's 15 s) is A5.5's rule; counting nothing for a reading without a place keeps a GPS gap from either hiding or inventing a deviation.
  - The planned pace needs no new route from Mapbox, so the arrival time works offline, as UC-06 5a asks.
  - Keeping the planned arrival as the baseline gives the delay a fixed point; storing a moving arrival time in its place would hide the delay it should show.
  - Sending the journey's summary at the start, rather than only at its end, is what lets a safety check of the journey reach the backend at all.
  - Reading what was asked from the RiskEvents and the trail the phone already keeps survives any restart without changing the SRS 4.4 data model; asking again after every restart would ask a user who already answered and, unanswered, start an emergency.
- SRS impact:
  - 5.1 Algorithms: the deviation, arrival-time and delay algorithms above (D1's "deviation, ETA and delay detection").
  - FR-16, BR-3: "remains beyond the threshold" is 3 readings in a row (A5.5); one safety check per time off the route.
  - FR-17, SRS 4.4 Journey.expectedArrivalAt: the stored value is the arrival planned at the start; the current arrival time is worked out after each reading and shown, not stored.
  - FR-18, BR-4: the delay is measured against the arrival planned at the start; one safety check per journey; none near the destination.
  - FR-21, API-10: the journey's summary is also sent when the journey starts, so its safety checks can sync during the journey.
  - UC-06 E3: after a restart, a check the journey already started isn't started again.

---

### D-048 · Active journey screen, ending and sync (step J5)
- Date: 2026-12-10 · Step: J5 · Decided by: developer (within FR-14, FR-15, FR-20, FR-21, UC-05, UC-06 E4, SRS 4.5 and D-045 to D-047; the screen from the team's Figma screenshot of frame 11, as the Figma connection was at its plan's limit)
- Decision:
  - **SCR-11 Active journey (FR-14 to FR-17, SRS 4.5 Fig. 5.11):** as in the Figma:
    - the header "Journey active";
    - the dark offline strip "You're offline. Monitoring continues on your phone." while the phone is offline;
    - the map with the route kept at the start, the user at the last place kept on the trail, and the destination;
    - a card with "To" and the destination, the status chip, "Arrival" and "Distance left";
    - End journey (outline, flag) beside a small SOS button;
    - the line "Hold SOS for 2 seconds for help."
  - **The figures:**
    - The arrival time is J4's current one (the rest of the route at the planned pace). The distance left is measured along the route from the last place.
    - **On route** is green with a tick. **Off route** is grey with a "route off" icon, since red is only for SOS, Hold to talk and "I need help" (§4 item 15). No chip shows before the first place.
    - The screen shows what the phone already knows as soon as the journey is read: the last place kept and its figures. It doesn't wait up to 10 s for the first reading. Before any place, the arrival time is the one planned at the start.
  - **The small SOS (FR-1):** the Home button, 60 px, with only "SOS". It is held for 2 seconds, as on Home, and starts the same manual emergency. The Figma shows no ring around it, so the red ring that fills during the hold appears only while it is held.
  - **The Journey tab:** it shows SCR-11 while a journey goes on, and SCR-10 Start journey otherwise. Without a journey there is no end option (FR-14's invalid input).
    - Start monitoring now leads straight to SCR-11 ("Start journey → Active journey", SRS 4.5); J2 went Home.
    - Home's journey card, while a journey goes on, says "Journey active" and "To <destination>", with **View journey**, which opens the Journey tab. The Figma has no frame for this, so the card keeps its layout and only the texts and the button change.
  - **"I'm safe" returns to Active journey (SRS 4.5):** after a safety check answered "I'm safe" while a journey goes on, the app goes to the Journey tab, so SCR-11. Without a journey, it goes Home as before (E3). The end of an emergency still goes Home ("I'm safe → End emergency → Home").
  - **End journey (FR-14, USE-4, UI-5):** the button asks to confirm in a dialog like SCR-15 ("End this journey?", "Monitoring of this journey stops.", Cancel / End journey), then ends the journey and goes Home ("End journey → Home", SRS 4.5). That is 2 taps from the journey interface.
    - **The dialog is not in the Figma:** it guards a stop of monitoring against a mis-tap, as SCR-15 guards the end of an emergency. The team can drop it; ending would then be one tap.
  - **What ending does (FR-14, FR-20):**
    - The end time (UTC) and the status `ended` are kept on the phone once, checked and written in one transaction. An end already kept is kept as it was and isn't queued again.
    - The change to the journeys stops the tracking (J3's journey following). Background location and its notification go when nothing else needs them, as in D-046.
    - The trail is now deleted 30 days after this end time (F4's clean-up at start-up).
    - An end that can't be kept on the phone is logged and shown on SCR-11 ("The journey couldn't be ended. Try again."), and the journey goes on.
  - **The ended summary (API-10, FR-21, BR-13, REL-5):** the summary is queued again with `endedAt` and status `ended` under the same `journey:<id>`, so the queue holds one operation per journey (FR-44). It reaches the backend after the safety checks it led to, or ahead of them when the start was never sent. Either way the journey reaches the backend before its checks (API-11). The queue's existing rule settles which:
    - **Offline from the start:** the end replaces the unsent start in its place in the queue, ahead of the journey's checks. The backend gets the ended summary, then the checks.
    - **The start was sent:** the end is queued after the checks, so they come first.
    - **Either way:** internet coming back sends everything at once (FR-48, PER-6). A failed send stays queued and goes again, and the PUT with the phone's ID makes no duplicate.
    - A summary that can't be queued is logged; the journey still ends (BR-14).
  - **SCR-11's map is built with the screen (found on the emulator):** Start monitoring replaces SCR-10 with SCR-11 on the Journey tab. When SCR-11 waited for the journey to be read before building its map, the new Mapbox map took the channel number of SCR-10's closing map while Mapbox was still releasing it, and the release then removed the new map's handler. The map never started: it showed the style's own place (New York), with no route and its scale bar, every time. SCR-11 now builds its map in its first frame, with nothing on it until the journey is read, so the two maps never share a channel. The same map then frames the route.
  - **Location turned off during a journey (FR-15, UC-06 E4, FR-55):**
    - F7's access check already runs on every return to the app. When the location permission is off while a journey goes on, SCR-11 shows a note ("Location is turned off for the app. Allow it all the time in phone settings so monitoring can follow your journey.") with **Open phone settings** (USE-6). The journey goes on, and F7 blocks the app once it ends.
    - The phone's location switch (not the permission) is FR-15's "location unavailable": the readings are skipped and tracking resumes when it returns (J3). There is no note for it.
- Checked:
  - 1,172 mobile tests (53 new), `flutter analyze` clean.
  - 61 mutations: 50 caught; 9 more after new tests (the UTC end time, the end of one user's journey only, the summary's and the progress's equality, a journey no longer followed when it is read, the arrival time along the route, and the small SOS's ring and text); 1 caught on its own run (the first run's Flutter tool hung); 1 caught once written to compile.
  - On the Android 16 emulator:
    - Start monitoring opened SCR-11, and the backend had the journey as active. The map started on 3 of 3 starts with the fix, and on 0 of 3 without it.
    - Left at the start, the journey's delay check came 30 min 4 s after the start (threshold 30 min). Unanswered, it escalated exactly 60 s later.
    - Offline, the strip showed. 330 m off the route, the deviation check came 38 s later; "I'm safe" returned to SCR-11, Off route, with the user beside the route.
    - Ended offline: the dialog, then Home, "PINGO is running" gone. Back online, the backend had the journey `ended` with its `endedAt` and the check `safe`. On a second journey, the ended summary arrived 2.1 s after airplane mode went off.
    - With "all the time" location revoked, the note showed on SCR-11, and Open phone settings opened PINGO's settings. Ended, the app was blocked on SCR-08 until location was allowed again.
    - The small SOS, held, opened SCR-13 with its map (trigger `manual`).
    - Test account deleted.
- Reason:
  - Showing SCR-11 on the Journey tab keeps the end option only where a journey goes on, and needs no new route.
  - A confirmation costs one tap within USE-4's three and stops an accidental end of monitoring.
  - Queuing the end under the journey's operation ID keeps one summary per journey. The queue's order rules already place it right in both cases, with no change to the queue.
- SRS impact:
  - SRS 4.5 SCR-11: the confirmation before End journey (if the team keeps it); the Off route chip is grey; the small SOS has no ring at rest.
  - SRS 4.5 SCR-09: Home's journey card while a journey goes on ("Journey active", "To <destination>", View journey).
  - FR-21, API-10: the summary is sent at the start (D-047) and again at the end, with the end time.

---

### D-049 · Journey module tests and performance check (step J6)
- Date: 2026-12-11 · Step: J6 · Decided by: developer (within PER-1 to PER-3, USE-2, DEP-7, FR-1, FR-6, FR-16, FR-19, UC-05 to UC-07, DECISIONS A3.14; no change to the app's code)
- Decision:
  - **Widget tests for SCR-10 to SCR-12:** most were written with J1 to J5 and E3. J6 adds what was missing:
    - SCR-10 and SCR-11 meet the tap target, label and contrast guidelines (UI-7):
      - SCR-10 with places found, then with the route;
      - SCR-11 offline and with location off, so the strip and the note are checked too.
    - Their titles are read as headings.
    - SCR-12 shows the words of each of the three reasons (`risk_threshold`, `route_deviation`, `journey_delay`), and only those.
    - The shared header marks its title as a heading but doesn't name the route, as Material's own header does on Android. SCR-12 and the dialogs name theirs. This was left as it is: changing it would touch every screen, and no requirement asks for it.
  - **The integration test (`mobile/integration_test/journey_flow_test.dart`, `integration_test`, A3.14):** it runs on an Android phone or emulator in real time:
    - the app's screens, services and timers, and an SQLCipher database file on the phone;
    - the same fakes as the widget tests for Firebase, the backend, the queue, Mapbox and the map view;
    - for the GPS, a **simulated drive** (DEP-7): J4's recorded `offRouteTrace` replayed at one reading every 15 s from Start monitoring, each reading stamped with the time it is given.
    - **Test 1:**
      - SCR-10, then Start monitoring, then SCR-11.
      - The third reading in a row beyond 100 m starts the `route_deviation` check on SCR-12.
      - No answer: after the user's 60 s the emergency starts (trigger `safety_check`) on SCR-13.
      - PER-2: the gaps between the stored points.
      - PER-3: from each reading to its progress shown, and from the confirming reading to the check.
    - **Test 2:** the SOS button held with a real touch, 20 times, timed from the end of the 2-second hold:
      - to the emergency state (PER-1);
      - to SCR-13 (USE-2).
    - **The figures:** the driver (`test_driver/integration_test.dart`) writes them to `build/integration_response_data.json`. The test fails when a limit isn't met.
    - **The harness:** `AccountHarness` takes an optional database, clock and location, so the same fakes serve the device test. The widget tests are unchanged.
  - **CI:** the integration test needs a phone, so CI doesn't run it. CI now checks its formatting, and `flutter analyze` checks its code.
  - **Results:** in `docs/test-results/J6-journey-performance.md`, with the raw figures beside it.
- Checked:
  - 1,177 mobile tests (5 new), `flutter analyze` clean.
  - 6 mutations, all caught:
    - each reason's words swapped (3);
    - the header no longer a heading;
    - the clear button without a label;
    - the offline strip's text the colour of the strip.
  - On the Android 16 emulator (debug build), both integration tests passed:
    - **The deviation:** the check came at the 8th reading, 62 ms after it.
    - **The escalation:** 60.03 s after the check's start.
    - **PER-2:** 11 gaps of 14.96 s to 15.00 s.
    - **PER-3:** 10 ms to 208 ms per reading. The 208 ms was the first reading, which also reads the journey from the database.
    - **PER-1:** 20 of 20 within 129 ms to 163 ms of the hold's end.
    - **USE-2:** 20 of 20 shown within 205 ms.
  - Two flaky runs were fixed in the test itself before the passing run:
    - The emulator's keyboard was still closing when the test tapped Start monitoring. The test now waits for it to go.
    - The 60 s was timed from the screen's change, a few milliseconds after the check's recorded start. It is now timed from the check's start to the emergency's.
- Reason:
  - A recorded drive replayed in real time exercises the same code a real drive does: the timers, the encrypted database and the screens. It is also repeatable, which a drive in traffic is not.
  - Timing from the end of the hold leaves out the user's own 2 seconds, which PER-1 doesn't count.
  - It does include Flutter's delay before reporting the press, so the figures are, if anything, high.
- SRS impact:
  - SRS 5.1 PER-1 to PER-3 and USE-2: the measured values for the verification section. The real-phone runs are still to come (CLAUDE.md §9).
  - DEP-7: the test journey data is `offRouteTrace` (and J4's `onRouteTrace` and `gpsJumpTrace`) on the Islamabad test route.

---

## D. SRS sections to complete or correct after development

The team asked to finish the pending SRS sections after development. This list says **what** is needed and **which step produces the input**. Step Q3 turns it into SRS-ready text.

### D1. Sections still pending

| SRS section | What's needed | Input comes from |
|---|---|---|
| **5.1 Algorithms** (says "Pending") | Algorithms for: safety check and escalation; deviation, ETA and delay detection; risk scoring and on-device learning; alert channel choice and retry; offline queue processing; profile backup encryption | E3, J4, R1, R2, C1, C4, F5, R4 (+ D-004) |
| **5.2 External APIs/SDKs** | Pin the exact versions used (mapbox_maps_flutter 3.36.1, A1.1); add confirmed plugins (Section A3); add Mapbox's Search Box API (B-3 = (a), D-044) | S3, F1, F4, J1 |
| **5.4 Implemented User Interface** | Replace the Figma images with screenshots of the real app; add the admin dashboard screens (the 5.4 summary mentions them) | Q2, A1–A5 |
| **5.5 Deployment** | Cloud provider, domain, certificate; name the Git host and CI tool in CI/CD (GitHub, GitHub Actions) | B-6, D1, D-006 |
| **4.7 Risk Analysis and Sprint Plan** | Rewrite (see D2 items 9 and 10) from the real phases and dates | D-002, D-003, `CLAUDE.md` progress |
| **6.1–6.6 Testing** and **Requirements Traceability Matrix** | Real test cases and measured results; RTM from test names (requirement IDs in test names) | J6, I4, R5, V4, P4, A5, Q1, Q2 |
| **Admin FRs and use cases** | Left out on purpose earlier; write them from what is built | A1–A5, B-5 |
| **FR-3 Discreet activation** | Name the action: a triple tap on the Home greeting, and what the user sees (D-038) | B-1 → D-038 |
| **BR-2 / 4.4 default values** | State the confirmed default values (only 15 % is in the SRS now) | A5 |
| **Figures** | Not in the 2 Dec Word file: Figure 4.1 box-and-line (drawn earlier, needs inserting in 4.2); Figure 4.2 deployment diagram (text refers to it, not drawn yet); the component diagram the Chapter 4 summary mentions | Team / later diagram session |

### D2. Inconsistencies found in the 2 Dec 2026 SRS (fix during handoff)

| # | Where | Problem | Fix |
|---|---|---|---|
| 1 | 1.2 Scope, Out of Scope | "incident details are typed text and captured photots only": conflicts with FR-38 and UC-11 (no photos), and has a typo | Depends on B-2 |
| 2 | 1.3 Modules (M1), FR-5, UC-02 step 6 | Still say a safety check follows an SOS. The agreed rule: **SOS goes straight to the emergency**; safety checks come only from risk detection and journey anomalies (BR-1 already says this) | Remove the SOS → safety check wording |
| 3 | FR-4 | "start the safety check (FR-5) or the emergency workflow, according to configuration" | Agreed behaviour: a high-risk condition always starts the safety check first (BR-1) |
| 4 | Chapter 1 opening paragraph | Ends with a stray phrase: "...safety platform Implementation of children tracking system on Android mobile terminals" (reference [2]'s title pasted into the text) | Delete the phrase |
| 5 | 1.1 Purpose | Says "Android-based" although the system targets Android and iOS; the second paragraph has repeated and jumbled sentences ("...the system.developers, and AI/system developers...", "System architects and designers..." twice); missing comma in "journey monitoring resilient" | Rewrite the paragraph |
| 6 | UC-02 | Preconditions hold the Postconditions text; stray bold and periods in Postconditions ("queueing**.**.") | Fix preconditions and formatting |
| 7 | SEC-8 measure | Lists "locations, incident details or passwords"; SED-18 and 4.6 also exclude tokens and passphrases | Align SEC-8 with SED-18 |
| 8 | FR-52 | Typo "invzzzite" | "invite" |
| 9 | 4.7 Risk table | Each risk is repeated across every column (R01 in every cell, and so on) | Rebuild the table |
| 10 | 4.7 Sprint plan | Sprint 2 says "**FastAPI** setup" (the backend is Node.js + Express, ADR-4); Sprints 1–2 marked "Completed" and Sprint 3 "In progress" although no code existed on 2 Dec; Sprint 3 describes server-side GPS ingestion and stored location history (journey sync is summary only, FR-21) | Rewrite from D-003 and actual progress |
| 11 | 6.1 Unit Testing | UT-01 to UT-10 show actual results and Pass/Fail before any code was written; they test server-side journey creation and location updates, "duplicate active journeys" and a "journey description" field, none of which are in the design; UT-04 sets "risk level high" on a deviation (BR-1 says a deviation starts a safety check); 6.6 totals come from these | Replace with real tests (Q1) |
| 12 | 3.3 BR-19 | Priority cell empty | Fill in (team) |
| 13 | 2.3 and 5.5 | Development environment says Flutter in Android Studio | Update per D-001 |
| 14 | 4.5 opening paragraph and 5.4 introduction | "Red is used only for emergency actions … and green only for 'I'm safe'", but the Figma also shows green status chips (Active, Online, Delivered) and a red dot in the emergency header | Say that red and green **buttons and actions** are only SOS, Hold to talk, I need help and "I'm safe"; statuses that are fine show green (D-027) |
