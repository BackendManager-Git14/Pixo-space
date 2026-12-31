# PIXO Migration & Database Collaboration Workflow

**ORM / Migration Tool:** Prisma `7.10.1` (`prisma.config.ts`, `prisma migrate`)

**Database Engine:** PostgreSQL `18`

**Migration History:** Single ordered history under `apps/api/prisma/migrations/`

---

## 1. Per-Developer Local Database Setup

Each developer must use **independent local databases** with private credentials in an uncommitted `.env` file (migrations are shared through Git, **never** through shared database instances):

- Development database: `pixo_dev_<developer_identifier>` (for example, `pixo_dev_krishna`)
- Test database: `pixo_test_<developer_identifier>` (for example, `pixo_test_krishna`)
- CI ephemeral database: `pixo_test_ci` (isolated GitHub Actions PostgreSQL `18` service — do not reuse locally)

Never point `TEST_DATABASE_URL` at a development, staging, shared, or production database, and never run destructive test operations against development or production databases.

### Environment Variables

```env
NODE_ENV=development
DATABASE_URL=postgresql://<USER>:<PASSWORD>@localhost:5432/pixo_dev_<id>?schema=public
TEST_DATABASE_URL=postgresql://<USER>:<PASSWORD>@localhost:5432/pixo_test_<id>?schema=public
# Application-managed key for encrypting MFA TOTP secrets (never store keys in PostgreSQL or Git).
# MFA_ENCRYPTION_KEY=<generate-strong-32-byte-secret-locally>
# MFA_ENCRYPTION_KEY_VERSION=v1
```

Both NestJS (`ConfigModule`) and Prisma CLI (`apps/api/prisma.config.ts`) load environment variables in this order:
`process.env` > `apps/api/.env` > repository-root `.env`.

---

## 2. Environment Contract & Migration Commands

### Environment Variable Contract

| Command / Operation                                 | Variable Read       | Guard Enforced?          |
| --------------------------------------------------- | ------------------- | ------------------------ |
| NestJS API (`dev:api`, `start`)                     | `DATABASE_URL`      | `validateEnv()`          |
| `db:migrate:deploy` / `db:migrate:status`           | `DATABASE_URL`      | Standard Prisma config   |
| `db:test:migrate:deploy` / `db:test:migrate:status` | `TEST_DATABASE_URL` | `assertSafeTestDatabase` |
| `test:integration` (`database.integration-spec.ts`) | `TEST_DATABASE_URL` | `assertSafeTestDatabase` |

Never assign the same database URL to both `DATABASE_URL` and `TEST_DATABASE_URL`. The `db:test:migrate:*` wrapper (`apps/api/scripts/prisma-test-migrate.mjs`) validates `NODE_ENV=test`, local loopback host, safe `pixo_test*` name, and distinctness from `DATABASE_URL`, then passes the verified `TEST_DATABASE_URL` as `DATABASE_URL` **only** inside its isolated child `prisma` CLI process.

### Authoring and Deploying Migrations

Always run through the workspace's pinned Prisma version (never a global install):

```bash
# Validate schema and regenerate client (required after clone, pull, or schema edit)
corepack pnpm --filter @pixo/api db:validate
corepack pnpm --filter @pixo/api db:generate

# Create a new forward migration on your local dev database (never use `prisma db push`)
corepack pnpm --filter @pixo/api exec prisma migrate dev --name <descriptive_name>

# Apply committed migrations to DATABASE_URL (dev database)
corepack pnpm --filter @pixo/api db:migrate:deploy
corepack pnpm --filter @pixo/api db:migrate:status

# Apply committed migrations to TEST_DATABASE_URL (guarded disposable test database)
# Requires NODE_ENV=test and a local pixo_test* database distinct from DATABASE_URL
corepack pnpm --filter @pixo/api db:test:migrate:deploy
corepack pnpm --filter @pixo/api db:test:migrate:status
```

### Offline Migration Diff (When Inspecting SQL Without a DB)

```bash
corepack pnpm --filter @pixo/api exec prisma migrate diff \
  --from-empty \
  --to-schema prisma/schema.prisma \
  --script
```

---

## 3. Team Collaboration Rules

1. **Never rewrite a migration already shared on `main`.** Treat merged migration files as immutable history.
2. **Use forward migrations for corrections.** Create a new migration to alter constraints, indexes, columns, or triggers.
3. **Resolve competing migration branches carefully.** Rebase onto `main` and regenerate **only your own unshared migration**; never edit another developer's committed migration.
4. **Require code review** for all changes affecting `schema.prisma`, foreign keys, `ON DELETE` rules, partial unique indexes, `CHECK` constraints, triggers, or indexes.
5. **Keep everything atomic in one PR:** update `schema.prisma`, `migration.sql`, integration tests, and `docs/database/DATABASE_SCHEMA_REFERENCE.md` together.
6. **Never commit secrets or local `.env` files**, and never use `prisma db push` as a substitute for committed migrations.

---

## 4. Safe Test-Database Guard & Integration Tests

Database integration tests run against real PostgreSQL `18` via `apps/api/jest.integration.config.cjs` and are protected by the single shared guard `apps/api/test/helpers/test-db.guard.mjs` (typed via `test-db.guard.d.mts`):

- Requires `NODE_ENV=test`.
- Requires `TEST_DATABASE_URL` to be present and valid (`postgres://` or `postgresql://`).
- Refuses non-local hosts (`localhost`, `127.0.0.1`, `::1`, `[::1]` only).
- Refuses database names that do not match `pixo_test` or `pixo_test_<developer_identifier>`, or contain forbidden segments (`prod`, `production`, `staging`, `stage`, `shared`, `dev` on underscore/start/end boundaries).
- Refuses `TEST_DATABASE_URL` pointing to the same database as `DATABASE_URL`.
- Never prints credentials or raw connection strings in errors or logs.

Run migrations and integration tests against your isolated disposable test DB (without setting `DATABASE_URL` equal to `TEST_DATABASE_URL`):

```powershell
# PowerShell
$env:NODE_ENV = 'test'
$env:TEST_DATABASE_URL = 'postgresql://<USER>:<PASSWORD>@localhost:5432/pixo_test_<id>?schema=public'
corepack pnpm --filter @pixo/api db:test:migrate:deploy
corepack pnpm --filter @pixo/api db:test:migrate:status
corepack pnpm --filter @pixo/api test:integration
```

---

## 5. Production Database Role Privileges (AuditEvent)

In addition to the `trg_audit_events_immutable` PostgreSQL trigger, production and staging databases must revoke mutating privileges on `audit_events` from the application runtime database role:

```sql
REVOKE UPDATE, DELETE, TRUNCATE ON TABLE "audit_events" FROM <app_runtime_role>;
```

---

## 6. Failed Migration Recovery Procedure

1. **Do not** manually drop tables or run destructive resets on shared/dev/production databases.
2. Inspect the failed state with `corepack pnpm --filter @pixo/api db:migrate:status`.
3. Inspect the `_prisma_migrations` table to identify the exact failed migration name and error log.
4. For **local disposable test databases**, recreate a fresh `pixo_test_<developer_identifier>` database and re-run `db:test:migrate:deploy` with `NODE_ENV=test`.
5. For **shared/staging/production databases**:
   - Fix the root cause forward in SQL (or roll back the partial DDL transaction if transactional).
   - Mark the resolved state explicitly using `prisma migrate resolve --applied <migration>` or `prisma migrate resolve --rolled-back <migration>` only after confirming actual database state matches.
   - Commit a forward migration for any corrective schema change and verify with `prisma migrate status`.

---

## 7. CI Workflow

[`.github/workflows/ci.yml`](../../.github/workflows/ci.yml) runs on every push/PR to `main` with an ephemeral `postgres:18` service (dummy CI credentials only):

1. `pnpm install --frozen-lockfile`
2. `pnpm format:check`
3. `pnpm lint`
4. `pnpm db:validate`
5. `pnpm db:generate`
6. `pnpm typecheck`
7. `pnpm db:test:migrate:deploy` + `pnpm db:test:migrate:status` on an empty PostgreSQL 18 test database (via guarded `TEST_DATABASE_URL`)
8. `pnpm test` (unit + safety-guard tests)
9. `pnpm test:integration` (real PostgreSQL 18 integrity suite)
10. `pnpm build` (web + API)
