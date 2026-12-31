# PIXO Prisma 7 Setup (`@pixo/api`)

This directory contains the Prisma 7 foundation for the PIXO backend modular monolith.

> **Current Stage (WP1):** Generator and datasource configuration only. No business models, enums, migrations, seed scripts, or test factories exist yet.

## Prisma 7 Architecture

- **Aligned versions (pinned):** `prisma@7.10.1`, `@prisma/client@7.10.1`, `@prisma/adapter-pg@7.10.1`, `pg@8.23.1`, `dotenv@18.0.10`.
- **Configuration file:** `apps/api/prisma.config.ts` (`defineConfig`). In Prisma 7, the datasource connection URL lives in `prisma.config.ts`, **not** in `schema.prisma`.
- **Generator:** `prisma-client` outputting native ESM TypeScript files to `apps/api/src/generated/prisma/` (gitignored).
- **Driver adapter:** `PrismaPg` (`@prisma/adapter-pg` + `pg`) injected via `PrismaService` inside `PrismaModule` (explicitly imported where needed — not `@Global()`).
- **Typechecking:** `apps/api/prisma.config.ts` is typechecked via `apps/api/tsconfig.config.json` (excluded from production `dist/`).

## Approved Schema Conventions (For Future WP2+ Models)

- UUID v4 primary keys and UUID foreign keys (`@db.Uuid`).
- `TIMESTAMPTZ(6)` timestamps stored in UTC (`@db.Timestamptz(6)`).
- PostgreSQL `snake_case` table and column names via `@@map` and `@map`.
- Prisma `camelCase` field names.

## Local PostgreSQL Prerequisites & Environment Configuration

- Install PostgreSQL `18` locally (Docker is not required for the current local setup).
- Each developer should create two separate local databases:
  - Development database (for example, `pixo_dev`)
  - Test database (for example, `pixo_test`)
- Copy `.env.example` at the repository root to a private local `.env` (or `apps/api/.env`) and set your local connection strings. **Never commit `.env` files or real credentials.**
- **Precedence:** Both NestJS (`ConfigModule`) and Prisma CLI (`apps/api/prisma.config.ts`) load environment variables in the same order: `process.env` > `apps/api/.env` > repository-root `.env`.
- `DATABASE_URL` and `TEST_DATABASE_URL` must use `postgres://` or `postgresql://`, include a host and database name, and must not be blank when set.
- `DATABASE_URL` is optional during WP1 foundation startup.
- `TEST_DATABASE_URL` is optional for ordinary backend startup and reserved for automated PostgreSQL integration tests. Env validation catches identical or obviously equivalent dev/test URLs, **but URL comparison alone cannot prove two URLs point to different physical databases** (authoritative DB-identity checks belong in the future test harness).

## Team Workflow Commands

Do not rely on globally installed Prisma. Run all commands through the workspace's pinned dependencies from the repository root (`pixo-platform/`):

```bash
# If pnpm is on PATH:
pnpm db:generate
pnpm db:validate
pnpm db:migrate:status
pnpm db:migrate:deploy

# On Windows shells without global pnpm shim:
corepack pnpm --filter @pixo/api db:generate
corepack pnpm --filter @pixo/api db:validate
corepack pnpm --filter @pixo/api db:migrate:status
corepack pnpm --filter @pixo/api db:migrate:deploy
```

### Prisma Client Generation (Required After Clone)

Generated output lives in `apps/api/src/generated/prisma/` and is excluded from Git. Run `db:generate` explicitly after a fresh clone, dependency install, pulling schema changes, or switching branches — before running `typecheck`, `test`, or `build`.

### pnpm 10 Build-Script Notice

pnpm 10 ignores dependency lifecycle build scripts by default (including `@prisma/engines@7.10.1`, `prisma@7.10.1`, `@parcel/watcher@2.6.0`, and `@scarf/scarf@1.4.0`). Do **not** blindly approve arbitrary build scripts. In the current WP1 setup, `prisma validate` and `prisma generate` succeed without approving them. Migration-specific script behavior will be verified once WP3 migration work begins.

### Migration Conventions (For Future WP3+)

- Migrations are committed under `apps/api/prisma/migrations/` as one ordered history for the modular monolith.
- Never edit, squash, or delete migrations that have been shared on `main`. Always create forward migrations.
- No destructive database reset scripts are provided here.

### Safety Rules

- Never point `TEST_DATABASE_URL` at your development database.
- Never commit local database dumps, `.env` files, or generated Prisma Client artifacts.
- Never print or log database connection strings or credentials.
