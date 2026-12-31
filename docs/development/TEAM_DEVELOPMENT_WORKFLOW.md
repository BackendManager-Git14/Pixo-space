# PIXO Team Development Workflow & AI Governance

**Status:** Active repository-level governance standard

**Team Size:** 4–5 developers (beginner / intermediate friendly)

**Current Stage:** Stage 1 (Architecture and Foundation) **Completed** (`c164ccc`) — Next task: **WP4** (Stage 2 preparation)

---

## 1. Authority & Source-of-Truth Hierarchy

The **Technical Architect and Project Lead** is the final authority for:

- Architecture and technical decisions.
- Product scope and interpretation of requirements.
- Work-package approval.
- Task allocation and dependency approval.
- Stage completion and acceptance.
- Git integration and release approval.

Developers and AI coding agents are **implementation contributors**. They must **not** independently make product or architectural decisions that require approval.

When resolving requirements or design questions, use this exact hierarchy:

1. `PIXO_MVP_PRD_Implementation_Reference_v2.pdf` _(PRD v2.0, maintained outside this public repository)_ — authoritative product requirements.
2. Approved architecture and database decisions recorded by the Technical Architect (see [`OPEN_DECISIONS.md`](../decisions/OPEN_DECISIONS.md)).
3. Current repository implementation and published database foundation (see [`DATABASE_SCHEMA_REFERENCE.md`](../database/DATABASE_SCHEMA_REFERENCE.md)).
4. Approved development roadmap and work-package specifications (this document and [`PROJECT_PROGRESS.md`](../PROJECT_PROGRESS.md)).
5. Other architecture proposals and historical discovery documents (for example, `PROJECT_DISCOVERY/18_PIXO_SYSTEM_CONTEXT_AND_HIGH_LEVEL_ARCHITECTURE.md`) — **reference material only**, not automatically approved.

### Non-Negotiable Source Rules

- PRD v2.0 is the sole product source of truth.
- Proposals are not approvals. Never silently convert `PROPOSED` or `OPEN` items into implemented decisions.
- Never resolve existing open decisions without explicit Technical Architect / Product Owner authorization.
- Never use the legacy PHP PIXO repository as an implementation source.
- Never modify or replace the published WP1–WP3 database foundation without an explicitly approved change.

---

## 2. Current Published Baseline (Stage 1 Completed)

- **Repository:** `https://github.com/BackendManager-Git14/Pixo-space.git` (`main`)
- **Published foundation commits:** WP1 (`7c56ff2`), WP2/WP3 (`d3b7e2a`), CI unit-test isolation fix (`c164ccc`)
- **Completed foundation:**
  - `pnpm` workspaces monorepo with React + TypeScript + Vite (`apps/web`) and NestJS + TypeScript (`apps/api`).
  - PostgreSQL `18` foundation and Prisma `7.10.1` (`prisma.config.ts`, `PrismaService`, `PrismaModule`).
  - Finalized schema: `37` models and `8` approved enums.
  - Initial committed migration (`20261231072000_init`) with custom PostgreSQL integrity constraints, partial unique indexes, composite foreign keys, deferred triggers, and append-only `AuditEvent` protection.
  - Developer-specific local database conventions (`pixo_dev_<developer_identifier>` / `pixo_test_<developer_identifier>`) and isolated CI database (`pixo_test_ci`).
  - Guarded test-migration wrapper, PostgreSQL `18` integration test suite (`14/14` passing), and green GitHub Actions CI.

---

## 3. Approved Application Development Roadmap (PRD v2.0 §16)

Keep development strictly dependency-driven. Do not expand MVP scope or implement deferred features (group chat, AI features, video processing, polls) without explicit approval.

| Stage       | Name                            | Status                    | Scope / Work Packages                                                                                                                                                                                                                                                  |
| ----------- | ------------------------------- | ------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Stage 1** | **Architecture and Foundation** | **Completed** (`c164ccc`) | Monorepo, web/API scaffolding, PostgreSQL 18 + Prisma 7, 37-model schema, initial migration & constraints, env config, CI & health checks                                                                                                                              |
| **Stage 2** | **Identity and Security**       | **Next**                  | **WP4** Application Architecture Alignment & Conventions · **WP5** Authentication & Session Management · **WP6** Email Verification, Password Recovery & MFA · **WP7** User Profiles, Privacy Settings & Account Security · **WP8** Follow, Follow Requests & Blocking |
| **Stage 3** | **Community Domain**            | Planned                   | Community CRUD, categories & tags, membership requests/approvals, owner/co-owner permissions, publishing permissions, bans, appeals & lifecycle                                                                                                                        |
| **Stage 4** | **Content Domain**              | Planned                   | Posts & drafts, post revisions/history, media attachments & processing, comments & direct 1-level replies, upvotes/downvotes, pinning & content lifecycle                                                                                                              |
| **Stage 5** | **Discovery**                   | Planned                   | Personalized & Latest feeds, Trending baseline, keyword search, pagination, privacy/block/ban-aware filtering                                                                                                                                                          |
| **Stage 6** | **Realtime Foundation**         | Planned                   | Authenticated WebSocket connections, scoped rooms, event contracts, acknowledgements, reconnection & resynchronization, presence privacy                                                                                                                               |
| **Stage 7** | **Messaging and Notifications** | Planned                   | **One-to-one conversations only** (group chats deferred), message requests & permissions, text & image messages, delivery/read indicators, online/offline presence, notification persistence/centre/toasts                                                             |
| **Final**   | **Release Readiness**           | Planned                   | Moderation & reporting integration, account/community lifecycle verification, security & privacy review, E2E testing, performance checks, deployment & operational readiness                                                                                           |

### Stage 2 Sequencing Note

**WP4** is the immediate next task. Once WP4 is reviewed and approved, proceed directly into authentication implementation (**WP5**). Do not invent unnecessary extra foundation tasks or repeat architecture-review cycles.

---

## 4. Mandatory Stage-Gated Development Workflow

```mermaid
flowchart LR
    A["Gate A: Stage Preparation"] --> B["Gate B: Task Decomposition"]
    B --> C["Gate C: Parallel Implementation"]
    C --> D["Gate D: Integration & Regression"]
    D --> E["Gate E: Stage Review & Closure"]
    E --> F["Gate F: Next-Stage Authorization"]
```

No stage may skip a gate.

### Gate A — Stage Preparation

Before starting implementation of a major stage:

1. Inspect current repository state and project progress.
2. Review relevant PRD v2.0 requirements.
3. Identify dependent modules and previously completed work.
4. Identify unresolved product and technical decisions in [`OPEN_DECISIONS.md`](../decisions/OPEN_DECISIONS.md).
5. Define stage scope and explicit exclusions.
6. Define expected deliverables.
7. Define testable acceptance criteria.
8. Identify tasks that can safely run **in parallel**.
9. Identify tasks that must run **sequentially**.
10. Obtain **Technical Architect approval** before writing implementation code.

### Gate B — Task Decomposition and Team Allocation

Once the stage plan is approved:

- Break the stage into small, independently testable work packages.
- Assign **one directly responsible owner** to each task.
- Document dependencies between tasks.
- Explicitly list the files/modules each task is allowed to modify.
- Freeze API contracts and shared interfaces **before** parallel implementation begins.
- Flag shared files requiring coordination.
- Designate integration responsibilities.

Do **not** allow two developers to independently implement the same domain or edit the same shared architectural files without coordination.

### Gate C — Parallel Implementation

Parallel work is allowed **only when** task boundaries and interfaces are approved and stable.

- Developers must respect declared dependencies.
- Frontend tasks may develop against an approved API contract or agreed mock responses while backend implementation progresses.
- Dependent domains must wait for prerequisite identity, authorization, or interface conventions (for example, profile work depends on the approved user identity and authenticated actor model; follow/block depends on user identity and privacy/authorization conventions).
- Final integration and acceptance **must** run against the real approved APIs — mocks are never accepted as final integration proof.
- Parallel work inside a stage does **not** authorize starting separate major product stages simultaneously.

### Gate D — Integration and Regression

After individual work packages finish:

1. Review pull requests.
2. Integrate compatible changes.
3. Resolve interface mismatches.
4. Run formatting checks (`prettier --check .`) and ESLint (`lint`).
5. Run TypeScript checks (`typecheck`).
6. Run unit tests (`test`).
7. Run PostgreSQL `18` integration tests (`test:integration`) where relevant.
8. Run frontend and backend production builds (`build`).
9. Run end-to-end tests for complete user workflows.
10. Verify security, authentication, privacy, and authorization boundaries.
11. Update relevant documentation.

Never declare a stage complete merely because individual tasks report "done."

### Gate E — Stage Review and Closure

The Technical Architect reviews:

- Requirement coverage against PRD v2.0.
- Functional behavior.
- Architecture compliance.
- Security and privacy.
- Database correctness and migration safety.
- API contract consistency.
- Frontend/backend integration.
- Automated test results (actual executed output).
- Documentation accuracy.
- Outstanding defects and risks.

A stage is **COMPLETE** only after acceptance criteria are met and the Technical Architect formally approves closure.

### Gate F — Next-Stage Authorization

Only after closure approval:

- Update [`PROJECT_PROGRESS.md`](../PROJECT_PROGRESS.md).
- Record completed work packages.
- Record remaining issues and open decisions.
- Confirm dependencies for the next stage.
- Obtain explicit authorization before beginning the next major stage.

---

## 5. How Work Is Divided Inside a Stage (Stage 2 Example)

Do **not** distribute every Stage 2 task on day one. Follow dependency order:

1. **Step 1 — WP4: Application Architecture Alignment & Conventions** _(sequential gate)_
   - Establish backend module conventions, API conventions, frontend conventions, error handling/validation, testing conventions, authentication integration approach, and shared development standards.
   - Must be reviewed and approved before WP5 begins.
2. **Step 2 — WP5: Authentication & Session Management** _(parallel after contract freeze)_
   - Freeze API contract and shared interfaces first.
   - Parallel assignments:
     - Backend registration / login / session implementation.
     - Frontend registration / login / logout integration.
     - Authentication test cases and test infrastructure.
   - Integrate and test the complete end-to-end auth flow before acceptance.
3. **Step 3 — WP6: Email Verification, Password Recovery & MFA** _(after WP5 identity/session interfaces stabilize)_
   - Parallel assignments where independent:
     - Email verification backend & delivery integration.
     - Password reset backend & frontend.
     - MFA backend & frontend.
     - Security tests & integration.
   - Integrate and verify complete recovery and MFA workflows.
4. **Step 4 — WP7: User Profiles & Privacy Settings**
   - Split profile management, privacy settings, and frontend profile UI once interfaces are stable.
5. **Step 5 — WP8: Social Graph (Follow, Follow Requests & Blocking)**
   - Begin only after user identity and privacy/authorization conventions are available.
6. **Step 6 — Stage 2 Integration & Closure**
   - Run full regression and E2E tests covering registration, verification, authentication, profile, and social graph workflows.
   - Do **not** begin Stage 3 until Stage 2 is formally accepted.

Apply the exact same dependency-driven pattern to Stages 3–7 and Final Release Readiness.

---

## 6. Team Collaboration & Git Workflow

### Branching Strategy

- `main` — accepted, stable integration branch (no direct commits from multiple developers).
- `feature/<work-package>-<short-description>` — individual feature work (e.g., `feature/wp5-auth-sessions`).
- `fix/<short-description>` — focused defect fixes (e.g., `fix/session-cookie-expiry`).

### Pull Request Checklist

Every pull request must:

- Reference its approved work package.
- Stay strictly within assigned task scope.
- Explain what was implemented and why.
- List relevant modules and files changed.
- Include executed tests and **actual** pass/fail results.
- Note database schema or migration changes (if any).
- List documentation updates.
- Identify known limitations or remaining open decisions.
- Receive review approval before merging into `main`.

### Database Collaboration

See [`MIGRATION_WORKFLOW.md`](../database/MIGRATION_WORKFLOW.md) for full commands and safety guard details:

- Every developer uses independent local databases: `pixo_dev_<developer_identifier>` and `pixo_test_<developer_identifier>`.
- CI uses its own isolated ephemeral `pixo_test_ci` database.
- Schema and migrations are shared through Git — **never** through shared database instances.
- Never share `.env` files or credentials.
- Never edit or rewrite a migration already merged into `main`; use forward migrations.
- Coordinate schema changes before editing to prevent branch conflicts.
- Run migration and PostgreSQL integration checks before merging database changes.

### Shared Files Requiring Coordination

Coordinate before modifying:

- Root `package.json` and `pnpm-workspace.yaml` / `pnpm-lock.yaml`
- `apps/api/prisma/schema.prisma` and `apps/api/prisma/migrations/`
- `eslint.config.mjs`, `tsconfig.base.json`, and app `tsconfig*.json`
- Shared frontend UI components and design tokens
- API contracts and OpenAPI specifications
- Global application configuration (`.env.example`, `.github/workflows/ci.yml`)

---

## 7. Mandatory Instructions for Every AI Coding Agent

Every team member using an AI coding assistant must instruct it to read [`README.md`](../../README.md) and this file (`docs/development/TEAM_DEVELOPMENT_WORKFLOW.md`) and follow all 20 rules:

1. Read the root `README.md` and `docs/development/TEAM_DEVELOPMENT_WORKFLOW.md`.
2. Inspect the current repository state before proposing or implementing changes.
3. Read the authoritative PRD v2.0 sections relevant to the assigned task.
4. Respect all approved architecture and database decisions.
5. Never use the legacy PHP codebase as an implementation source.
6. Never invent product requirements or silently resolve open decisions.
7. Implement **only** the explicitly assigned and approved task.
8. Do not modify unrelated modules or files.
9. Do not introduce unnecessary dependencies or architectural complexity.
10. Keep code understandable and maintainable for a beginner/intermediate team.
11. Follow existing naming, module, error-handling, and testing conventions.
12. Add meaningful tests for new behavior.
13. Never weaken security checks, safety guards, or tests just to make a build pass.
14. Never commit secrets, credentials, or private `.env` files.
15. Never run destructive database commands without verifying the target and receiving authorization.
16. Do not commit, push, merge, or release unless explicitly authorized.
17. Report actual test results. Never claim a test passed unless it actually ran and succeeded.
18. Report assumptions, blockers, open decisions, and out-of-scope observations separately.
19. Do not start the next work package without explicit authorization.
20. Do not mark a task or stage complete without evidence and acceptance review.

### Required AI Task Reporting Format

Deliver every AI task report directly in the team conversation or PR/task discussion (not as an unnecessary separate report file):

1. Task and assigned scope.
2. Initial repository state (branch, `HEAD`, working tree).
3. Requirements followed.
4. Files created, modified, and deleted.
5. Implementation summary.
6. Tests executed and actual results.
7. Build, lint, and typecheck results.
8. Security and data-integrity observations.
9. Deviations from the task specification.
10. Open issues and blockers.
11. Git branch and commit details (if authorized).
12. Acceptance criteria status.
13. Confirmation that no unauthorized next-stage work was started.

---

## 8. When to Proceed vs. When to Wait

| Situation                                                                                | Required Action                                                                                                             |
| ---------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------- |
| Task is approved, interfaces/contracts are frozen, file scope is isolated                | Proceed in parallel on a `feature/<wp>-<desc>` branch                                                                       |
| Requirement or open decision is ambiguous                                                | Stop that sub-task, record in [`OPEN_DECISIONS.md`](../decisions/OPEN_DECISIONS.md), and request Technical Architect review |
| Shared file (`package.json`, `schema.prisma`, global config, API contract) needs changes | Coordinate with the Technical Architect and affected task owners before editing                                             |
| Individual WP finishes while sibling WPs are pending                                     | Open PR for review; wait for Gate D integration before declaring stage progress complete                                    |
| All WPs in a stage pass Gate D                                                           | Wait for Gate E Technical Architect review and Gate F authorization before starting the next stage                          |

---

## 9. Related Repository Documents

- [`README.md`](../../README.md) — Project overview, stack, setup, and verified scripts.
- [`PROJECT_PROGRESS.md`](../PROJECT_PROGRESS.md) — Current phase checkpoint and change-control rules.
- [`OPEN_DECISIONS.md`](../decisions/OPEN_DECISIONS.md) — Approved decisions and remaining `OPEN` items.
- [`DATABASE_DESIGN_ROADMAP.md`](../database/DATABASE_DESIGN_ROADMAP.md) — Historical DB design Phases 0–8 baseline.
- [`DATABASE_SCHEMA_REFERENCE.md`](../database/DATABASE_SCHEMA_REFERENCE.md) — Published 37-model schema and PostgreSQL 18 integrity rules.
- [`MIGRATION_WORKFLOW.md`](../database/MIGRATION_WORKFLOW.md) — Per-developer DB setup, guarded test migrations, and CI workflow.
