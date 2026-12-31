import { assertSafeTestDatabase, orderCanonicalParticipants } from './test-db.guard.mjs';

describe('assertSafeTestDatabase', () => {
  it('accepts isolated local pixo_test_<developer> when NODE_ENV=test', () => {
    const target = assertSafeTestDatabase({
      NODE_ENV: 'test',
      DATABASE_URL: 'postgresql://dev:devpass@localhost:5432/pixo_dev_krishna?schema=public',
      TEST_DATABASE_URL:
        'postgresql://test:testpass@127.0.0.1:5432/pixo_test_krishna?schema=public',
    });

    expect(target.databaseName).toBe('pixo_test_krishna');
    expect(target.host).toBe('127.0.0.1');
    expect(target.schema).toBe('public');
  });

  it('accepts safe developer identifiers that merely start with dev (e.g. devon)', () => {
    const target = assertSafeTestDatabase({
      NODE_ENV: 'test',
      TEST_DATABASE_URL: 'postgresql://test:testpass@localhost:5432/pixo_test_devon?schema=public',
    });

    expect(target.databaseName).toBe('pixo_test_devon');
  });

  it('accepts unset DATABASE_URL when TEST_DATABASE_URL is a valid isolated local test DB', () => {
    const target = assertSafeTestDatabase({
      NODE_ENV: 'test',
      TEST_DATABASE_URL: 'postgresql://test:testpass@localhost:5432/pixo_test_ci?schema=public',
    });

    expect(target.databaseName).toBe('pixo_test_ci');
  });

  it('rejects non-test NODE_ENV', () => {
    expect(() =>
      assertSafeTestDatabase({
        NODE_ENV: 'development',
        TEST_DATABASE_URL: 'postgresql://u:p@localhost:5432/pixo_test_alice',
      }),
    ).toThrow(/NODE_ENV must be "test"/);
  });

  it('rejects missing TEST_DATABASE_URL', () => {
    expect(() => assertSafeTestDatabase({ NODE_ENV: 'test' })).toThrow(
      /TEST_DATABASE_URL is not configured/,
    );
  });

  it('rejects remote hosts without leaking credentials', () => {
    const secret = 'super-secret-password-99';
    let message = '';
    try {
      assertSafeTestDatabase({
        NODE_ENV: 'test',
        TEST_DATABASE_URL: `postgresql://admin:${secret}@db.example.com:5432/pixo_test_ci`,
      });
    } catch (err) {
      message = err instanceof Error ? err.message : String(err);
    }

    expect(message).toMatch(/non-local host/);
    expect(message).not.toContain(secret);
  });

  it('rejects production, staging, dev, shared, or unrecognized database names', () => {
    for (const dbName of [
      'pixo_prod',
      'pixo_dev_krishna',
      'pixo_test_dev',
      'pixo_test_staging',
      'pixo_test_shared',
      'postgres',
    ]) {
      expect(() =>
        assertSafeTestDatabase({
          NODE_ENV: 'test',
          TEST_DATABASE_URL: `postgresql://u:p@localhost:5432/${dbName}`,
        }),
      ).toThrow(/unrecognized database/);
    }
  });

  it('rejects TEST_DATABASE_URL matching DATABASE_URL across loopback aliases', () => {
    expect(() =>
      assertSafeTestDatabase({
        NODE_ENV: 'test',
        DATABASE_URL: 'postgresql://u:p@localhost:5432/pixo_test_krishna?schema=public',
        TEST_DATABASE_URL: 'postgres://other:other@127.0.0.1/pixo_test_krishna',
      }),
    ).toThrow(/same database as DATABASE_URL/);
  });
});

describe('orderCanonicalParticipants', () => {
  const low = '11111111-1111-4111-8111-111111111111';
  const high = '22222222-2222-4222-8222-222222222222';

  it('returns identical ordering regardless of input order', () => {
    expect(orderCanonicalParticipants(low, high)).toEqual([low, high]);
    expect(orderCanonicalParticipants(high, low)).toEqual([low, high]);
  });

  it('rejects self-conversations', () => {
    expect(() => orderCanonicalParticipants(low, low)).toThrow(/Self-conversations/);
  });
});
