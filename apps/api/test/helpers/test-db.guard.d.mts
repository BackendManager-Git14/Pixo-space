export interface ValidatedTestDbTarget {
  connectionString: string;
  host: string;
  port: string;
  databaseName: string;
  schema: string;
  normalizedTarget: string;
}

export function assertSafeTestDatabase(env?: NodeJS.ProcessEnv): ValidatedTestDbTarget;

export function orderCanonicalParticipants(userA: string, userB: string): [string, string];
