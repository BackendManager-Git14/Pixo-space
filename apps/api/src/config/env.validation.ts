export type NodeEnv = 'development' | 'test' | 'production';

export interface AppEnv {
  NODE_ENV: NodeEnv;
  API_PORT: number;
  WEB_ORIGIN: string;
  DATABASE_URL?: string;
  TEST_DATABASE_URL?: string;
}

const VALID_NODE_ENVS = new Set<NodeEnv>(['development', 'test', 'production']);
const VALID_PG_PROTOCOLS = new Set(['postgres:', 'postgresql:']);
const LOOPBACK_HOSTS = new Set(['localhost', '127.0.0.1', '::1', '[::1]']);

function parseOptionalDatabaseUrl(
  rawValue: unknown,
  varName: 'DATABASE_URL' | 'TEST_DATABASE_URL',
): { value: string; normalizedTarget: string } | undefined {
  if (rawValue === undefined) {
    return undefined;
  }

  if (typeof rawValue !== 'string' || rawValue.trim().length === 0) {
    throw new Error(`${varName} must be a non-empty PostgreSQL connection URL when provided.`);
  }

  const trimmed = rawValue.trim();
  let parsed: URL;

  try {
    parsed = new URL(trimmed);
  } catch {
    throw new Error(`${varName} is not a valid URL.`);
  }

  if (!VALID_PG_PROTOCOLS.has(parsed.protocol)) {
    throw new Error(`${varName} must use the postgres:// or postgresql:// protocol.`);
  }

  if (!parsed.hostname) {
    throw new Error(`${varName} must include a database hostname.`);
  }

  const dbName = parsed.pathname.replace(/^\/+/, '');
  if (!dbName) {
    throw new Error(`${varName} must include a database name.`);
  }

  const lowerHost = parsed.hostname.toLowerCase();
  const canonicalHost = LOOPBACK_HOSTS.has(lowerHost) ? 'localhost' : lowerHost;
  const port = parsed.port || '5432';
  let decodedDbName: string;
  try {
    decodedDbName = decodeURIComponent(dbName);
  } catch {
    decodedDbName = dbName;
  }
  const schema = parsed.searchParams.get('schema')?.trim() || 'public';

  return {
    value: trimmed,
    normalizedTarget: `${canonicalHost}:${port}/${decodedDbName}?schema=${schema}`,
  };
}

export function validateEnv(config: Record<string, unknown>): AppEnv {
  const rawNodeEnv = typeof config.NODE_ENV === 'string' ? config.NODE_ENV : 'development';
  if (!VALID_NODE_ENVS.has(rawNodeEnv as NodeEnv)) {
    throw new Error(
      `Invalid NODE_ENV "${rawNodeEnv}". Expected one of: development, test, production.`,
    );
  }

  const rawPort = config.API_PORT ?? '3000';
  const port = Number(rawPort);
  if (!Number.isInteger(port) || port < 1 || port > 65535) {
    throw new Error(`Invalid API_PORT "${String(rawPort)}". Expected integer between 1 and 65535.`);
  }

  const webOrigin =
    typeof config.WEB_ORIGIN === 'string' && config.WEB_ORIGIN.trim().length > 0
      ? config.WEB_ORIGIN.trim()
      : 'http://localhost:5173';

  const database = parseOptionalDatabaseUrl(config.DATABASE_URL, 'DATABASE_URL');
  const testDatabase = parseOptionalDatabaseUrl(config.TEST_DATABASE_URL, 'TEST_DATABASE_URL');

  // Best-effort safeguard against accidental reuse of the same dev/test URL.
  // Note: URL comparison alone CANNOT prove two URLs point to different physical
  // PostgreSQL databases (e.g., DNS aliases, proxies, tunnels, or differing roles).
  // Authoritative database-identity verification belongs in the test harness.
  if (database && testDatabase && database.normalizedTarget === testDatabase.normalizedTarget) {
    throw new Error('TEST_DATABASE_URL must point to a separate database from DATABASE_URL.');
  }

  return {
    NODE_ENV: rawNodeEnv as NodeEnv,
    API_PORT: port,
    WEB_ORIGIN: webOrigin,
    DATABASE_URL: database?.value,
    TEST_DATABASE_URL: testDatabase?.value,
  };
}
