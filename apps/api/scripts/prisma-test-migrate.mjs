import { execFileSync } from 'node:child_process';
import path from 'node:path';
import { config as loadEnv } from 'dotenv';
import { assertSafeTestDatabase } from '../test/helpers/test-db.guard.mjs';

const ALLOWED_SUBCOMMANDS = new Set(['deploy', 'status']);
const subcommand = process.argv[2];

if (!subcommand || !ALLOWED_SUBCOMMANDS.has(subcommand)) {
  console.error('Usage: node scripts/prisma-test-migrate.mjs <deploy|status>');
  process.exit(1);
}

const apiRoot = path.resolve(import.meta.dirname, '..');

// Load optional local .env files with repo precedence:
// process.env > apps/api/.env > repository-root .env
loadEnv({ path: path.resolve(apiRoot, '.env'), quiet: true });
loadEnv({ path: path.resolve(apiRoot, '../../.env'), quiet: true });

let target;
try {
  target = assertSafeTestDatabase(process.env);
} catch (error) {
  console.error(error instanceof Error ? error.message : String(error));
  process.exit(1);
}

const prismaBin = path.resolve(apiRoot, 'node_modules/prisma/build/index.js');

// Pass the verified TEST_DATABASE_URL as DATABASE_URL only to the isolated child
// Prisma CLI process. The caller's shell environment and .env remain unchanged.
execFileSync(process.execPath, [prismaBin, 'migrate', subcommand], {
  cwd: apiRoot,
  env: {
    ...process.env,
    DATABASE_URL: target.connectionString,
  },
  stdio: 'inherit',
});
