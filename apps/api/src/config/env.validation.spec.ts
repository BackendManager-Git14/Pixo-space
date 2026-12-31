import { validateEnv } from './env.validation.js';

describe('validateEnv', () => {
  it('allows omitted DATABASE_URL and TEST_DATABASE_URL during foundation stage', () => {
    const env = validateEnv({});
    expect(env.NODE_ENV).toBe('development');
    expect(env.API_PORT).toBe(3000);
    expect(env.WEB_ORIGIN).toBe('http://localhost:5173');
    expect(env.DATABASE_URL).toBeUndefined();
    expect(env.TEST_DATABASE_URL).toBeUndefined();
  });

  it('accepts distinct valid PostgreSQL development and test URLs', () => {
    const env = validateEnv({
      NODE_ENV: 'test',
      DATABASE_URL: 'postgresql://user_dev:pass_dev@localhost:5432/pixo_dev?schema=public',
      TEST_DATABASE_URL: 'postgres://user_test:pass_test@127.0.0.1:5432/pixo_test?schema=public',
    });

    expect(env.DATABASE_URL).toContain('/pixo_dev');
    expect(env.TEST_DATABASE_URL).toContain('/pixo_test');
  });

  it('rejects blank or whitespace-only database URLs', () => {
    expect(() => validateEnv({ DATABASE_URL: '' })).toThrow(/DATABASE_URL must be a non-empty/);
    expect(() => validateEnv({ TEST_DATABASE_URL: '   ' })).toThrow(
      /TEST_DATABASE_URL must be a non-empty/,
    );
  });

  it('rejects invalid URLs and unsupported protocols without leaking credentials', () => {
    const secret = 'my-secret-value';
    let caught: unknown;
    try {
      validateEnv({ DATABASE_URL: `mysql://user:${secret}@localhost:3306/pixo` });
    } catch (err) {
      caught = err;
    }

    expect(caught).toBeInstanceOf(Error);
    expect((caught as Error).message).toContain('postgres:// or postgresql://');
    expect((caught as Error).message).not.toContain(secret);

    expect(() => validateEnv({ DATABASE_URL: 'not-a-url' })).toThrow(
      /DATABASE_URL is not a valid URL/,
    );
    expect(() => validateEnv({ DATABASE_URL: 'postgresql://localhost:5432/' })).toThrow(
      /must include a database name/,
    );
  });

  it('rejects identical or obviously equivalent dev and test database URLs', () => {
    expect(() =>
      validateEnv({
        DATABASE_URL: 'postgresql://user:pass@localhost:5432/pixo_dev?schema=public',
        TEST_DATABASE_URL: 'postgresql://user:pass@localhost:5432/pixo_dev?schema=public',
      }),
    ).toThrow(/TEST_DATABASE_URL must point to a separate database/);

    expect(() =>
      validateEnv({
        DATABASE_URL: 'postgresql://user:pass@localhost:5432/pixo_dev?schema=public',
        TEST_DATABASE_URL: 'postgres://other:other@127.0.0.1/pixo_dev',
      }),
    ).toThrow(/TEST_DATABASE_URL must point to a separate database/);

    expect(() =>
      validateEnv({
        DATABASE_URL: 'postgresql://user:pass@[::1]:5432/pixo_dev?schema=public&sslmode=disable',
        TEST_DATABASE_URL:
          'postgresql://user:pass@localhost/pixo_dev?sslmode=disable&schema=public',
      }),
    ).toThrow(/TEST_DATABASE_URL must point to a separate database/);
  });

  it('rejects invalid NODE_ENV and API_PORT', () => {
    expect(() => validateEnv({ NODE_ENV: 'staging' })).toThrow(/Invalid NODE_ENV/);
    expect(() => validateEnv({ API_PORT: '99999' })).toThrow(/Invalid API_PORT/);
  });
});
