# PIXO

**A modern community and social platform for meaningful conversations, community participation, and real-time interaction.**

PIXO is a community-oriented social platform where users can discover communities, connect with people, publish content, participate in discussions, and communicate through direct messaging.

The project is being developed as a modular, maintainable, secure full-stack application. Its architecture is designed to support a small collaborative development team and a staged MVP delivery.

**Project status:** Foundation / architecture and database design phase.

---

## Documentation Index

- [Database Design Roadmap](docs/database/DATABASE_DESIGN_ROADMAP.md) — Conceptual entity inventory, Phases 0–8, exit gates, and database rules to investigate.
- [Database Schema Reference](docs/database/DATABASE_SCHEMA_REFERENCE.md) — WP3 finalized 37-model schema, custom PostgreSQL 18 constraints, triggers, and referential actions.
- [Migration & Collaboration Workflow](docs/database/MIGRATION_WORKFLOW.md) — Per-developer DB setup, migration commands, test-DB safety guard, failed-migration recovery, and CI.
- [Open Decisions Register](docs/decisions/OPEN_DECISIONS.md) — Product, architecture, and API decisions (resolved WP3 items and remaining `OPEN` items).
- [Project Progress & Change Control](docs/PROJECT_PROGRESS.md) — Task checkpoint table and mandatory sequential roadmap rules.

---

## Product Requirements Source of Truth

The authoritative product requirements document is:

`PIXO_MVP_PRD_Implementation_Reference_v2.pdf` _(Version 2.0, dated 29 December 2026)_.

> **Note:** The authoritative PRD PDF is maintained outside this public repository and is not committed here.

It defines the current MVP scope, functional requirements, roles, workflows, conceptual data model, API guidance, real-time requirements, security expectations, testing expectations, delivery roadmap, and open product decisions.

**Important rules:**

- The PRD is the authoritative product requirements source.
- Preserve the PRD's `APPROVED`, `PROPOSED`, `OPEN`, and `DEFERRED` statuses.
- A proposal in an architecture report is not automatically an approved decision.
- The conceptual ER/data model is not a finalized Prisma schema.
- Do not silently resolve open product decisions.
- Do not introduce additional features simply because they seem useful.
- Any proposed change to the approved MVP scope or architecture must be raised for Product Owner review before implementation.

---

## MVP Scope

The MVP includes:

- User registration, login, authentication, and account management.
- User profiles and privacy settings.
- Following and social graph interactions.
- Community creation, discovery, membership, and governance.
- Community posts with image attachments.
- Comments and replies.
- Voting on supported content targets.
- Personalized and community feeds.
- Keyword-based search and discovery.
- One-to-one direct messaging.
- Notifications and unread-state management.
- Reporting, moderation, and administration.
- Media upload, processing, and access control.
- Onboarding and interest selection.
- Account and content lifecycle handling.

### Messaging Scope

The MVP includes **one-to-one direct conversations only**. It supports text messages and image attachments, with:

- User-controlled message permissions: everyone, followers only, or nobody.
- Message requests where applicable.
- Real-time message updates.
- Delivery and read indicators.
- User-controlled online visibility.

Group chats are deferred.

### Explicitly Deferred Features

Do **not** implement these as part of the current MVP:

- Group messaging.
- AI assistant or AI chatbot.
- Semantic or AI-powered search.
- AI summaries or recommendations.
- Video upload and video-processing features.
- Polls.
- Other features not established in the MVP requirements.

These may be considered in a future roadmap, but must not be added to the current implementation without explicit approval.

---

## User Roles and Access Model

The PRD identifies these formal roles:

1. **PIXO Owner**
2. **PIXO Administrator**
3. **Optional Platform Moderator**
4. **Community Owner** (including co-owners)
5. **Community Member**

The PRD also identifies contextual user states such as:

- Guest or visitor
- Unverified registered user
- Verified non-member

These states must not be casually converted into additional formal roles.

**Authorization must be enforced by the backend.** Frontend visibility alone is not authorization.

---

## Technology Stack

| Layer                   | Technology                                    |
| ----------------------- | --------------------------------------------- |
| Frontend                | React + TypeScript                            |
| Frontend tooling        | Vite                                          |
| Backend                 | Node.js + NestJS + TypeScript                 |
| Database                | PostgreSQL                                    |
| ORM                     | Prisma                                        |
| Styling                 | Tailwind CSS                                  |
| UI components           | shadcn/ui                                     |
| API                     | REST                                          |
| API documentation       | OpenAPI / Swagger                             |
| Real-time communication | To be finalized during architecture decisions |
| Repository structure    | pnpm workspaces monorepo                      |
| Architecture style      | Modular monolith                              |
| Authentication approach | Secure cookie-based sessions                  |

Do not replace these choices with another framework, database, ORM, or architecture without an explicit decision.

### Runtime and Tools

The development environment was initialized with:

- Node.js `v24.11.1`
- `pnpm` `10.34.10` through Corepack
- PostgreSQL `18.6`
- Prisma `7.10.1` (`@prisma/client@7.10.1`, `@prisma/adapter-pg@7.10.1`, `pg@8.23.1`)
- TypeScript `5.9.3`
- ESLint `9`
- Prettier `3`

Versions in package manifests and `pnpm-lock.yaml` are authoritative for the actual installed project. Do not update dependencies merely because newer versions exist.

---

## Monorepo Structure

### Current Repository Contents

```text
pixo-platform/
├── apps/
│   ├── web/                  # React + TypeScript + Vite frontend shell
│   └── api/                  # NestJS + TypeScript backend foundation
├── docs/
│   ├── database/
│   │   └── DATABASE_DESIGN_ROADMAP.md
│   ├── decisions/
│   │   └── OPEN_DECISIONS.md
│   └── PROJECT_PROGRESS.md
├── .env.example
├── .gitignore
├── .prettierignore
├── .prettierrc
├── eslint.config.mjs
├── package.json
├── pnpm-lock.yaml
├── pnpm-workspace.yaml
├── tsconfig.base.json
└── README.md
```

### Intended Workspace Organization (Target)

```text
pixo-platform/
├── apps/
│   ├── web/                  # React frontend
│   └── api/                  # NestJS backend
├── packages/
│   ├── ui/                   # Shared UI package; scope to remain minimal (not yet created)
│   └── config/               # Shared configuration (not yet created)
├── docs/                     # Project documentation and decisions
├── .env.example
├── .gitignore
├── package.json
├── pnpm-lock.yaml
├── pnpm-workspace.yaml
├── tsconfig.base.json
├── eslint.config.mjs
├── .prettierrc
└── README.md
```

Shared packages (`packages/ui`, `packages/config`) are not yet created and will only be added when justified during approved implementation tasks.

---

## Architecture Principles

PIXO follows a **modular monolith** architecture:

- One deployable backend application.
- Clearly separated domain modules.
- Explicit module ownership and dependency boundaries.
- Centralized shared infrastructure.
- Domain logic must not be duplicated across modules.
- Each domain module owns its data and persistence operations.
- Cross-module communication should use documented public service interfaces or events.
- Avoid circular dependencies.
- Avoid unnecessary abstractions and premature microservices.
- Keep the implementation understandable for a team of approximately 4–5 beginner/intermediate developers.

Architecture priorities:

1. Security and privacy.
2. Maintainability.
3. Clear responsibilities.
4. Reliable data integrity.
5. Testability.
6. Practical implementation complexity.
7. Future extensibility without premature engineering.

---

## Backend Module Architecture

The current proposed module decomposition is a **design baseline, not a finalized implementation**:

- `AuthModule`
- `UsersModule`
- `SocialGraphModule`
- `CommunitiesModule`
- `PostsModule`
- `CommentsModule`
- `VotesModule`
- `FeedModule`
- `SearchModule`
- `MessagingModule`
- `NotificationsModule`
- `ModerationModule`
- `AdminModule`
- `LifecycleModule`
- `MediaModule`

Important ownership guidance:

- `AuthModule` owns credentials, password hashes, sessions, authentication tokens, and MFA-related authentication responsibilities if required by approved requirements.
- `UsersModule` owns user profile and identity information, preferences, and user-facing profile operations.
- `CommunitiesModule` owns communities, memberships, community ownership, and community governance.
- `PostsModule` owns posts and their lifecycle.
- `CommentsModule` owns comments and replies.
- `VotesModule` owns voting records and vote-target integrity.
- `MessagingModule` owns conversations, participants, messages, and message requests.
- `MediaModule` owns media metadata and storage integration.
- `LifecycleModule` coordinates account/content lifecycle workflows, while individual domain modules retain ownership of their own records.
- Shared infrastructure must not become a dumping ground for domain logic.

Final module boundaries and dependency rules must be reviewed before implementation. None of these domain modules are scaffolded yet.

---

## Frontend Architecture

The frontend uses React, TypeScript, and Vite.

Expected principles:

- Feature-oriented organization.
- Reusable UI components.
- Typed API integration.
- Centralized API client configuration.
- Proper loading, empty, error, and success states.
- Form validation.
- Accessible components.
- Responsive design.
- No direct database or backend-internal imports.

A generated OpenAPI client is a proposed integration approach, not permission to invent or finalize API contracts before the API design phase.

---

## API Conventions

REST is the selected API style.

The API version prefix, exact endpoint paths, DTOs, response shapes, status codes, pagination conventions, and error formats must be finalized in the API contract phase.

`/api/v1` is a **proposal**, not yet a final approved decision. The current backend foundation exposes `GET /`, `GET /health`, and Swagger UI at `/docs` without forcing a global `/api/v1` prefix.

Swagger/OpenAPI documentation should accurately describe implemented endpoints.

---

## Security Principles

Security must be built into the architecture from the beginning:

- Secure cookie-based authentication sessions.
- Backend-enforced authorization.
- Proper password hashing.
- CSRF protection where required by the cookie-based session design.
- Input validation and output handling.
- Rate limiting for sensitive operations.
- Privacy-aware data access.
- Secure media authorization.
- Prevention of unauthorized access to private community and user content.
- Auditable administrative and moderation actions.
- Safe secret and environment-variable handling.
- No hardcoded production credentials.
- No sensitive values committed to Git.

Do not invent detailed retention, deletion, token-expiry, or recovery policies where the PRD leaves them open.

---

## Testing Expectations

Testing should cover relevant behavior at each implementation stage:

- Unit tests.
- Module integration tests.
- API integration tests.
- Database constraints and migration tests.
- Authentication and authorization tests.
- Privacy and access-control tests.
- Real-time messaging tests.
- Frontend component tests.
- End-to-end workflow tests.

Tests must be introduced alongside implementation, not postponed until the entire product is complete.

---

## Development Setup

Docker is **not** required; the current development environment uses a locally installed PostgreSQL 18 service.

> **Database note:** Prisma 7 tooling (`WP1`), the finalized 37-model / 8-enum schema, initial PostgreSQL `18` migration SQL with custom integrity constraints/triggers, integration test suite, and CI workflow (`WP3`) are implemented in source. Seed scripts are **not yet implemented**. `DATABASE_URL` and `TEST_DATABASE_URL` remain optional for backend startup during foundation work; live migration deployment and integration tests require configuring a local `pixo_test_<developer_identifier>` database.

1. Install the supported Node.js LTS version (`>=22.0.0`; initialized with `v24.11.1`).
2. Enable or use Corepack (provides pinned `pnpm@10.34.10`).
3. Ensure PostgreSQL `18` is installed locally if you plan to configure database connections. Each developer must maintain two separate local databases with private credentials: `pixo_dev_<developer_identifier>` for development (for example, `pixo_dev_krishna`) and `pixo_test_<developer_identifier>` for automated tests (for example, `pixo_test_krishna`). GitHub Actions CI uses a separate ephemeral `pixo_test_ci` database. Migrations are shared through Git, never through shared database instances. Never point `TEST_DATABASE_URL` at your development database or run destructive test operations against development or production databases.
4. Install dependencies from the repository root:

   ```bash
   # If pnpm is enabled globally on PATH:
   pnpm install

   # If the global pnpm shim is unavailable:
   corepack pnpm install
   ```

   _(pnpm 10 ignores dependency build scripts by default — including `@prisma/engines@7.10.1` and `prisma@7.10.1`. Do not blindly approve arbitrary scripts; current `validate`/`generate` tooling works without approving them. Migration-time behavior will be verified when migration work begins.)_

5. **Generate Prisma Client (required after fresh clone, install, or schema changes):**

   The generated client at `apps/api/src/generated/prisma/` is gitignored. Generate it before running `typecheck`, `test`, or `build`:

   ```bash
   # Using global pnpm:
   pnpm db:generate

   # Using Corepack directly:
   corepack pnpm --filter @pixo/api db:generate
   ```

6. Copy `.env.example` to a private local `.env` at the repository root (or `apps/api/.env`) and configure developer-specific `DATABASE_URL` and `TEST_DATABASE_URL` values when database integration begins. Both NestJS and Prisma CLI load `apps/api/.env` first, then fall back to repository-root `.env`. Never commit `.env` or real credentials.
7. Start the applications:

   ```bash
   # Using global pnpm:
   pnpm dev          # Run frontend and backend in parallel
   pnpm dev:web      # Frontend only (http://localhost:5173)
   pnpm dev:api      # Backend only (http://localhost:3000 | /health | /docs)

   # Using Corepack directly (no global pnpm shim required):
   corepack pnpm --filter @pixo/web dev
   corepack pnpm --filter @pixo/api dev
   ```

See [`apps/api/prisma/README.md`](apps/api/prisma/README.md) for detailed Prisma 7 setup and workflow guidance.

### Verified Package Scripts

**Root (`package.json`):**

| Script                   | Command                                                     | Purpose                                         |
| ------------------------ | ----------------------------------------------------------- | ----------------------------------------------- |
| `dev`                    | `pnpm --parallel --filter @pixo/web --filter @pixo/api dev` | Run both dev servers                            |
| `dev:web`                | `pnpm --filter @pixo/web dev`                               | Run `@pixo/web` dev server                      |
| `dev:api`                | `pnpm --filter @pixo/api dev`                               | Run `@pixo/api` dev server                      |
| `build`                  | `pnpm -r build`                                             | Build all workspace apps                        |
| `lint`                   | `eslint .`                                                  | Run ESLint across workspace                     |
| `typecheck`              | `pnpm -r typecheck`                                         | Run TypeScript checks across apps               |
| `test`                   | `pnpm -r test`                                              | Run unit tests across apps                      |
| `test:integration`       | `pnpm --filter @pixo/api test:integration`                  | Run PostgreSQL 18 integration tests             |
| `format`                 | `prettier --write .`                                        | Format files with Prettier                      |
| `format:check`           | `prettier --check .`                                        | Verify Prettier formatting                      |
| `db:generate`            | `pnpm --filter @pixo/api db:generate`                       | Generate Prisma Client (gitignored)             |
| `db:validate`            | `pnpm --filter @pixo/api db:validate`                       | Validate `apps/api/prisma/schema.prisma`        |
| `db:migrate:status`      | `pnpm --filter @pixo/api db:migrate:status`                 | Check migration status on `DATABASE_URL`        |
| `db:migrate:deploy`      | `pnpm --filter @pixo/api db:migrate:deploy`                 | Apply committed migrations to `DATABASE_URL`    |
| `db:test:migrate:status` | `pnpm --filter @pixo/api db:test:migrate:status`            | Check status on guarded `TEST_DATABASE_URL`     |
| `db:test:migrate:deploy` | `pnpm --filter @pixo/api db:test:migrate:deploy`            | Apply migrations to guarded `TEST_DATABASE_URL` |

_(When the global `pnpm` shim is unavailable, run recursive commands directly with `corepack pnpm -r <script>`, database commands with `corepack pnpm --filter @pixo/api <script>`, and root lint/format with `corepack pnpm lint` / `corepack pnpm format:check`.)_

**App-level scripts:**

- `@pixo/web`: `dev`, `build`, `preview`, `lint`, `typecheck`, `test` (Vitest).
- `@pixo/api`: `dev`, `build`, `start`, `lint`, `typecheck` (checks `src/`, `prisma.config.ts`, and `test/`), `test` (Jest in ESM mode), `test:integration` (guarded PostgreSQL 18 suite), `db:generate`, `db:validate`, `db:migrate:status`, `db:migrate:deploy`, `db:test:migrate:status`, `db:test:migrate:deploy`.

### Standard Verification Order (Fresh Clone)

```bash
corepack pnpm install --frozen-lockfile
corepack pnpm --filter @pixo/api db:validate
corepack pnpm --filter @pixo/api db:generate
corepack pnpm exec prettier --check .
corepack pnpm lint
corepack pnpm -r typecheck
corepack pnpm -r test
corepack pnpm -r build
```

---

## Current Implementation Status

**Task 05 — Monorepo initialization: Completed.**

The initial monorepo includes:

- React/Vite frontend application (`apps/web`).
- NestJS backend application (`apps/api`).
- pnpm workspace configuration.
- TypeScript configuration (`tsconfig.base.json` + app configs).
- ESLint and Prettier.
- Initial landing and not-found pages.
- Initial API root (`GET /`) and health (`GET /health`) endpoints.
- Swagger setup (`/docs`).
- Basic automated tests.
- Environment validation foundation.
- Local PostgreSQL environment ready for future integration.

Task 05 verification checkpoint (recorded prior to this documentation task):

- Lint passed.
- Formatting checks passed.
- Type checks passed.
- Frontend test passed.
- Backend tests passed.
- Production builds passed.
- Frontend dev server returned HTTP `200`.
- Backend health endpoint returned a successful response.
- Swagger documentation endpoint returned HTTP `200`.

_Re-run checks whenever code or configuration is changed._

### Not Yet Implemented

- Seed data scripts (awaiting approved category/interest lists).
- Authentication and session application flows.
- User and community domain functionality.
- Posts, comments, and votes.
- Messaging implementation.
- Notifications.
- Media storage integration.
- Moderation workflows.
- Production deployment configuration.

---

## Development Workflow and AI Assistant Instructions

Any AI coding assistant working on PIXO must follow these rules:

1. Read this README before proposing or editing code.
2. Read the authoritative PRD before making product decisions.
3. Read the [Database Design Roadmap](docs/database/DATABASE_DESIGN_ROADMAP.md) and [Open Decisions Register](docs/decisions/OPEN_DECISIONS.md) before database work.
4. Inspect the current implementation before changing it.
5. Follow the existing stack and workspace conventions.
6. Work only on the current approved task and phase.
7. Do not add unrequested functionality.
8. Do not silently change an approved decision.
9. Do not skip ahead in the roadmap.
10. Do not create migrations before the database design is reviewed and approved.
11. Do not change unrelated files.
12. Run relevant checks after implementation.
13. Report what was changed, what was tested, what passed, what failed, and what remains open.
14. Do not create additional documentation/report files unless the task explicitly requires them.
15. Ask for Product Owner review when a requirement or decision is unclear instead of inventing a solution.

---

## Product Ownership and Decision Authority

The Product Owner approves product scope and product behavior.

Architecture proposals and technical implementation recommendations must be clearly distinguished from approved decisions.

A developer or AI assistant must **not** independently change:

- MVP scope.
- Authentication model.
- Data ownership boundaries.
- Privacy rules.
- Role and permission semantics.
- Deletion and retention semantics.
- Message lifecycle behavior.
- Community governance rules.
- Architectural technology choices.

Record any proposed change in [docs/decisions/OPEN_DECISIONS.md](docs/decisions/OPEN_DECISIONS.md) for review.
