export type NodeEnv = 'development' | 'test' | 'production';

export interface AppEnv {
  NODE_ENV: NodeEnv;
  API_PORT: number;
  WEB_ORIGIN: string;
  DATABASE_URL?: string;
}

const VALID_NODE_ENVS = new Set<NodeEnv>(['development', 'test', 'production']);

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

  const databaseUrl =
    typeof config.DATABASE_URL === 'string' && config.DATABASE_URL.trim().length > 0
      ? config.DATABASE_URL.trim()
      : undefined;

  return {
    NODE_ENV: rawNodeEnv as NodeEnv,
    API_PORT: port,
    WEB_ORIGIN: webOrigin,
    DATABASE_URL: databaseUrl,
  };
}
