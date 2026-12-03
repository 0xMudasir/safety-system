# Session Log (archive)

Older session entries moved here from `CLAUDE.md` §10, which keeps only the latest five. Newest at the bottom.

Format: `- **YYYY-MM-DD · <step IDs>:** what was done · decisions taken (D-xxx) · what's next`

---
- **2026-12-02 · Planning:** Created README, CLAUDE.md, DEVELOPMENT_PLAN, DECISIONS and the SRS snapshot. Checkpoint modules: M1, M4, M3. SRS conflicts listed in DECISIONS D2. Next: S1 (ask for Git host), then S3 (confirm Section A) before B1.
- **2026-12-02 · S1:** Private GitHub repo created and pushed; GitHub Actions CI runs repository checks (commit messages, no ignored files tracked) and each app's lint + tests once that app exists; `.githooks/commit-msg`, `.gitignore`, `.gitattributes`, `.editorconfig`, `.vscode/extensions.json`. Decisions D-006 (answers B-7) and D-007; A1.1 version check recorded for S3. Heads-up for F1: `flutter --version` fails on this PC (`git fetch --tags` exits 128). CI passed on test PR #1, though runs showed up late because of a GitHub Actions outage that day. Next: S2, then S3.
- **2026-12-02 · S2:** `infra/docker-compose.yml` (postgres:18.7 with named volume and health check, coturn 4.19.2 with shared-secret auth) and `infra/.env.example`. Verified: TCP login on 127.0.0.1:5433, wrong password refused, data survives down/up, TURN allocates with the right secret and refuses a wrong one. D-008. Single developer: PRs are merged by the developer (D-006). Next: S3.
- **2026-12-02 · S3:** Section A confirmed as proposed (D-009); A1.1 takes patches only (firebase-admin 14.5.1, drift 2.35.4). D-002, D-004, D-007 confirmed. Still open: A3.13 (J3), A4.3 (A1). Phase 0 complete. Next: B1.
- **2026-12-03 · B1:** Merged PRs #1–#3 (merge commits). Backend scaffold: Express 5 + TypeScript 6.0.3 strict (typescript-eslint doesn't support TS 7 yet), config validated at start-up, pino logger with SEC-8 redaction, central error handler with the six 5.3 codes, `validateRequest`, helmet, API-01, multi-stage non-root Dockerfile; 29 Vitest + Supertest tests. Checked by hand: dev server, fail-fast, Docker image (non-root, clean SIGTERM stop). D-010. Next: B2.
