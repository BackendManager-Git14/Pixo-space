const VALID_PG_PROTOCOLS = new Set(['postgres:', 'postgresql:']);
const LOOPBACK_HOSTS = new Set(['localhost', '127.0.0.1', '::1', '[::1]']);
const SAFE_TEST_DB_PATTERN = /^pixo_test(_[a-z0-9_]+)?$/i;
const FORBIDDEN_DB_SEGMENT_PATTERN = /(^|_)(prod|production|staging|stage|shared|dev)($|_)/i;

function parsePgUrl(rawUrl, varName) {
  const trimmed = rawUrl.trim();
  if (!trimmed) {
    throw new Error(`${varName} must be a non-empty PostgreSQL connection URL.`);
  }

  let parsed;
  try {
    parsed = new URL(trimmed);
  } catch {
    throw new Error(`${varName} is not a valid URL.`);
  }

  if (!VALID_PG_PROTOCOLS.has(parsed.protocol)) {
    throw new Error(`${varName} must use the postgres:// or postgresql:// protocol.`);
  }

  if (!parsed.hostname) {
    throw new Error(`${varName} must include a hostname.`);
  }

  const rawDbName = parsed.pathname.replace(/^\/+/, '');
  if (!rawDbName) {
    throw new Error(`${varName} must include a database name.`);
  }

  let databaseName;
  try {
    databaseName = decodeURIComponent(rawDbName);
  } catch {
    databaseName = rawDbName;
  }

  const lowerHost = parsed.hostname.toLowerCase();
  const canonicalHost = LOOPBACK_HOSTS.has(lowerHost) ? 'localhost' : lowerHost;
  const port = parsed.port || '5432';
  const schema = parsed.searchParams.get('schema')?.trim() || 'public';

  return {
    connectionString: trimmed,
    host: lowerHost,
    port,
    databaseName,
    schema,
    normalizedTarget: `${canonicalHost}:${port}/${databaseName.toLowerCase()}?schema=${schema}`,
  };
}

/**
 * Strictly validates that destructive or test-mutating operations only ever
 * target an isolated local/CI test PostgreSQL database.
 *
 * Never includes credentials or raw connection strings in thrown errors.
 */
export function assertSafeTestDatabase(env = process.env) {
  if (env.NODE_ENV !== 'test') {
    throw new Error(
      `Refusing to run test database operation: NODE_ENV must be "test" (got "${env.NODE_ENV ?? 'unset'}").`,
    );
  }

  if (!env.TEST_DATABASE_URL || env.TEST_DATABASE_URL.trim().length === 0) {
    throw new Error(
      'Refusing to run test database operation: TEST_DATABASE_URL is not configured.',
    );
  }

  const testTarget = parsePgUrl(env.TEST_DATABASE_URL, 'TEST_DATABASE_URL');

  if (!LOOPBACK_HOSTS.has(testTarget.host)) {
    throw new Error(
      `Refusing to run test database operation against non-local host "${testTarget.host}".`,
    );
  }

  if (
    !SAFE_TEST_DB_PATTERN.test(testTarget.databaseName) ||
    FORBIDDEN_DB_SEGMENT_PATTERN.test(testTarget.databaseName)
  ) {
    throw new Error(
      `Refusing to run test database operation against unrecognized database "${testTarget.databaseName}". Expected "pixo_test" or "pixo_test_<developer_identifier>".`,
    );
  }

  if (env.DATABASE_URL && env.DATABASE_URL.trim().length > 0) {
    const devTarget = parsePgUrl(env.DATABASE_URL, 'DATABASE_URL');
    if (devTarget.normalizedTarget === testTarget.normalizedTarget) {
      throw new Error(
        'Refusing to run test database operation: TEST_DATABASE_URL targets the same database as DATABASE_URL.',
      );
    }
  }

  return testTarget;
}

/**
 * Orders two UUIDs canonically for one-to-one Conversation uniqueness (GAP-04).
 */
export function orderCanonicalParticipants(userA, userB) {
  const a = userA.toLowerCase();
  const b = userB.toLowerCase();
  if (a === b) {
    throw new Error('Self-conversations are not permitted.');
  }
  return a < b ? [a, b] : [b, a];
}
