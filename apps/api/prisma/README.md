# PIXO Prisma 7 Setup (`@pixo/api`)

This directory contains the Prisma 7 configuration, **WP3 finalized domain schema** (`37` models, `8` approved enums), and the initial ordered migration history (`20261231072000_init`) including custom PostgreSQL `18` integrity constraints, partial unique indexes, composite foreign keys, and triggers.

See:

- [`docs/database/DATABASE_SCHEMA_REFERENCE.md`](../../../docs/database/DATABASE_SCHEMA_REFERENCE.md) — full model inventory, custom SQL constraints, referential actions, and app-enforced rules.
- [`docs/database/MIGRATION_WORKFLOW.md`](../../../docs/database/MIGRATION_WORKFLOW.md) — team collaboration rules, safe test-DB guard, CI workflow, and failed-migration recovery.

## Prisma 7 Architecture

- **Aligned versions (pinned):** `prisma@7.10.1`, `@prisma/client@7.10.1`, `@prisma/adapter-pg@7.10.1`, `pg@8.23.1`, `dotenv@18.0.10`.
- **Configuration file:** `apps/api/prisma.config.ts` (`defineConfig`). In Prisma 7, the datasource connection URL lives in `prisma.config.ts`, **not** in `schema.prisma`.
- **Generator:** `prisma-client` outputting native ESM TypeScript files to `apps/api/src/generated/prisma/` (gitignored).
- **Driver adapter:** `PrismaPg` (`@prisma/adapter-pg` + `pg`) injected via `PrismaService` inside `PrismaModule` (explicitly imported where needed — not `@Global()`).
- **Typechecking:** `apps/api/prisma.config.ts` is typechecked via `apps/api/tsconfig.config.json`; test files are typechecked via `apps/api/tsconfig.test.json`.

## Model Inventory (37 Entities)

| Domain / Owner                                               | Models                                                                                                                                             |
| ------------------------------------------------------------ | -------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Identity, Roles & Auth** (`UsersModule`, `AuthModule`)     | `User`, `PlatformRoleAssignment`, `Session`, `EmailVerificationToken`, `PasswordResetToken`, `MfaFactor`, `MfaRecoveryCode`, `UserPrivacySettings` |
| **Onboarding** (`UsersModule`)                               | `Interest`, `UserInterest`                                                                                                                         |
| **Social Graph** (`SocialGraphModule`)                       | `Follow`, `FollowRequest`, `Block`                                                                                                                 |
| **Communities** (`CommunitiesModule`)                        | `Category`, `Community`, `CommunityOwner`, `CommunityMembership`, `CommunityBan`, `CommunityTag`                                                   |
| **Content** (`PostsModule`, `CommentsModule`, `VotesModule`) | `Post`, `PostRevision`, `PostDraft`, `Comment`, `Vote`                                                                                             |
| **Media** (`MediaModule`, `PostsModule`, `MessagingModule`)  | `Media`, `PostMedia`, `MessageMedia`                                                                                                               |
| **Messaging** (`MessagingModule`)                            | `Conversation`, `ConversationParticipant`, `Message`, `MessageRequest`                                                                             |
| **Notifications** (`NotificationsModule`)                    | `Notification`                                                                                                                                     |
| **Moderation** (`ModerationModule`)                          | `Report`, `ModerationAction`, `Appeal`                                                                                                             |
| **Shared Infrastructure** (`AuditService`, Outbox)           | `AuditEvent`, `OutboxEvent`                                                                                                                        |

## Local PostgreSQL Prerequisites & Environment Configuration

- Install PostgreSQL `18` locally (Docker is not required for local setup).
- Each developer must maintain two independent local databases (migrations are shared via Git, never via shared database instances):
  - Development: `pixo_dev_<developer_identifier>` (for example, `pixo_dev_krishna`)
  - Test: `pixo_test_<developer_identifier>` (for example, `pixo_test_krishna`)
- GitHub Actions CI uses its own isolated ephemeral `pixo_test_ci` database.
- Never run destructive test operations against development or production databases.
- Copy `.env.example` at the repository root to a private local `.env` (or `apps/api/.env`). **Never commit `.env` files, real credentials, or MFA encryption keys.**
- **Precedence:** Both NestJS (`ConfigModule`) and Prisma CLI (`apps/api/prisma.config.ts`) load environment variables in order: `process.env` > `apps/api/.env` > repository-root `.env`.

## Team Workflow Commands

Run through the workspace's pinned dependencies from the repository root (`pixo-platform/`):

```bash
# Using global pnpm:
pnpm db:validate
pnpm db:generate
pnpm db:migrate:deploy       # targets DATABASE_URL (dev DB)
pnpm db:migrate:status       # targets DATABASE_URL (dev DB)
pnpm db:test:migrate:deploy  # guarded — targets TEST_DATABASE_URL (pixo_test*)
pnpm db:test:migrate:status  # guarded — targets TEST_DATABASE_URL (pixo_test*)
pnpm test:integration        # guarded — targets TEST_DATABASE_URL (pixo_test*)

# On Windows shells without global pnpm shim:
corepack pnpm --filter @pixo/api db:validate
corepack pnpm --filter @pixo/api db:generate
corepack pnpm --filter @pixo/api db:migrate:deploy
corepack pnpm --filter @pixo/api db:migrate:status
corepack pnpm --filter @pixo/api db:test:migrate:deploy
corepack pnpm --filter @pixo/api db:test:migrate:status
corepack pnpm --filter @pixo/api test:integration
```

Generated client output lives in `apps/api/src/generated/prisma/` (gitignored). Run `db:generate` after a fresh clone, dependency install, pulling schema changes, or switching branches — before running `typecheck`, `test`, or `build`.

### pnpm 10 Build-Script Notice

pnpm 10 ignores dependency lifecycle build scripts by default (including `@prisma/engines@7.10.1`, `prisma@7.10.1`, `@parcel/watcher@2.6.0`, and `@scarf/scarf@1.4.0`). Do **not** blindly approve arbitrary build scripts. Current `prisma validate`, `prisma generate`, and `prisma migrate diff` succeed without approving them.

### Seed Data Rule

No seed scripts exist yet. Reference category and interest names must not be invented in seed data until approved lists are placed in the repository.
