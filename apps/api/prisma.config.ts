import path from 'node:path';
import { config as loadEnv } from 'dotenv';
import { defineConfig } from 'prisma/config';

// Load env files with the same precedence as NestJS ConfigModule:
// process.env > apps/api/.env > repository-root .env
// dotenv does not overwrite variables that are already set.
loadEnv({ path: path.resolve(import.meta.dirname, '.env'), quiet: true });
loadEnv({ path: path.resolve(import.meta.dirname, '../../.env'), quiet: true });

/**
 * Prisma 7 configuration for @pixo/api.
 *
 * Database credentials must be supplied via local environment variables
 * (never commit real credentials). `datasource.url` remains undefined when
 * unset so `prisma validate` and `prisma generate` still succeed without a `.env`.
 */
export default defineConfig({
  schema: 'prisma/schema.prisma',
  migrations: {
    path: 'prisma/migrations',
  },
  datasource: {
    url: process.env.DATABASE_URL,
  },
});
