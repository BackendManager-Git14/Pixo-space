import { Logger } from '@nestjs/common';
import type { ConfigService } from '@nestjs/config';
import type { AppEnv } from '../../config/env.validation.js';
import { PrismaService } from './prisma.service.js';

function createConfigService(databaseUrl?: string): ConfigService<AppEnv, true> {
  const values: AppEnv = {
    NODE_ENV: 'test',
    API_PORT: 3000,
    WEB_ORIGIN: 'http://localhost:5173',
    DATABASE_URL: databaseUrl,
  };

  return {
    get<K extends keyof AppEnv>(key: K): AppEnv[K] {
      return values[key];
    },
  } as unknown as ConfigService<AppEnv, true>;
}

function stubAsyncMethod<T extends object, K extends keyof T>(
  target: T,
  key: K,
  impl: () => Promise<void>,
): { calls: number; restore: () => void } {
  const original = target[key];
  const state = {
    calls: 0,
    restore: () => {
      target[key] = original;
    },
  };
  target[key] = (() => {
    state.calls += 1;
    return impl();
  }) as unknown as T[K];
  return state;
}

describe('PrismaService', () => {
  const placeholderSecret = 'super-secret-placeholder-pass';
  const placeholderUrl = `postgresql://placeholder_user:${placeholderSecret}@127.0.0.1:5432/unused`;

  it('handles absent DATABASE_URL safely without connecting', async () => {
    const service = new PrismaService(createConfigService(undefined));

    expect(service.isConfigured()).toBe(false);
    await expect(service.onModuleInit()).resolves.toBeUndefined();
    expect(() => service.client).toThrow(/DATABASE_URL is not configured/);
    await expect(service.onModuleDestroy()).resolves.toBeUndefined();
  });

  it('returns the same PrismaClient instance when DATABASE_URL is configured', async () => {
    const service = new PrismaService(createConfigService(placeholderUrl));

    expect(service.isConfigured()).toBe(true);
    const first = service.client;
    const second = service.client;
    expect(first).toBe(second);

    const disconnect = stubAsyncMethod(first, '$disconnect', async () => undefined);
    await service.onModuleDestroy();
    expect(disconnect.calls).toBe(1);
    disconnect.restore();
  });

  it('connects once on successful onModuleInit when configured', async () => {
    const service = new PrismaService(createConfigService(placeholderUrl));
    const connect = stubAsyncMethod(service.client, '$connect', async () => undefined);
    const disconnect = stubAsyncMethod(service.client, '$disconnect', async () => undefined);

    await expect(service.onModuleInit()).resolves.toBeUndefined();
    expect(connect.calls).toBe(1);

    await service.onModuleDestroy();
    expect(disconnect.calls).toBe(1);
    connect.restore();
    disconnect.restore();
  });

  it('cleans up failed client and redacts credentials when $connect fails', async () => {
    const logged: string[] = [];
    const originalError = Logger.prototype.error;
    Logger.prototype.error = ((...args: unknown[]) => {
      logged.push(args.map(String).join(' '));
    }) as typeof Logger.prototype.error;

    try {
      const service = new PrismaService(createConfigService(placeholderUrl));
      const initialClient = service.client;

      const connect = stubAsyncMethod(initialClient, '$connect', async () => {
        throw new Error(`Connection refused for ${placeholderUrl}`);
      });
      const disconnect = stubAsyncMethod(initialClient, '$disconnect', async () => {
        throw new Error('Disconnect failure ignored');
      });

      let caught: unknown;
      try {
        await service.onModuleInit();
      } catch (err) {
        caught = err;
      }

      expect(connect.calls).toBe(1);
      expect(disconnect.calls).toBe(1);
      expect(caught).toBeInstanceOf(Error);

      const thrownMessage = (caught as Error).message;
      expect(thrownMessage).toContain('Database connection failed');
      expect(thrownMessage).not.toContain(placeholderSecret);
      expect(thrownMessage).not.toContain(placeholderUrl);

      const loggedText = logged.join(' ');
      expect(loggedText).not.toContain(placeholderSecret);
      expect(loggedText).not.toContain(placeholderUrl);

      // Failed client must not remain cached; next access creates a fresh instance
      const nextClient = service.client;
      expect(nextClient).not.toBe(initialClient);

      const nextDisconnect = stubAsyncMethod(nextClient, '$disconnect', async () => undefined);
      await service.onModuleDestroy();
      nextDisconnect.restore();
      connect.restore();
      disconnect.restore();
    } finally {
      Logger.prototype.error = originalError;
    }
  });

  it('disconnects once on repeated onModuleDestroy calls', async () => {
    const service = new PrismaService(createConfigService(placeholderUrl));
    const disconnect = stubAsyncMethod(service.client, '$disconnect', async () => undefined);

    await service.onModuleDestroy();
    await service.onModuleDestroy();

    expect(disconnect.calls).toBe(1);
    disconnect.restore();
  });
});
