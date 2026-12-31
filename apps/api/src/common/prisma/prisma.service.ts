import { Injectable, Logger, type OnModuleDestroy, type OnModuleInit } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { PrismaPg } from '@prisma/adapter-pg';
import type { AppEnv } from '../../config/env.validation.js';
import { PrismaClient } from '../../generated/prisma/client.js';

/**
 * Shared Prisma 7 PostgreSQL client wrapper managed by NestJS DI.
 *
 * Uses composition so the backend can start safely while DATABASE_URL is
 * optional during the foundation stage, without instantiating a broken client
 * or creating duplicate PrismaClient instances.
 */
@Injectable()
export class PrismaService implements OnModuleInit, OnModuleDestroy {
  private readonly logger = new Logger(PrismaService.name);
  private readonly databaseUrl?: string;
  private prismaClient: PrismaClient | null = null;

  constructor(private readonly configService: ConfigService<AppEnv, true>) {
    this.databaseUrl = this.configService.get('DATABASE_URL', { infer: true });
  }

  /**
   * Returns true when DATABASE_URL is configured.
   */
  isConfigured(): boolean {
    return typeof this.databaseUrl === 'string' && this.databaseUrl.length > 0;
  }

  /**
   * Returns the single managed PrismaClient instance.
   * Throws a clear error (without leaking credentials) if DATABASE_URL is absent.
   */
  get client(): PrismaClient {
    if (!this.isConfigured()) {
      throw new Error(
        'DATABASE_URL is not configured. Configure a local .env file before accessing the database client.',
      );
    }

    if (!this.prismaClient) {
      const adapter = new PrismaPg({
        connectionString: this.databaseUrl,
      });
      this.prismaClient = new PrismaClient({ adapter });
    }

    return this.prismaClient;
  }

  async onModuleInit(): Promise<void> {
    if (!this.isConfigured()) {
      this.logger.log('DATABASE_URL is not configured; skipping database connection on startup.');
      return;
    }

    const client = this.client;

    try {
      await client.$connect();
      this.logger.log('Connected to PostgreSQL via Prisma.');
    } catch (error) {
      this.prismaClient = null;
      await client.$disconnect().catch(() => undefined);

      const safeErrorName = error instanceof Error ? error.name : 'UnknownError';
      this.logger.error(
        `Failed to connect to PostgreSQL via Prisma (${safeErrorName}). Verify DATABASE_URL and database availability.`,
      );
      throw new Error(
        `Database connection failed (${safeErrorName}). Check local PostgreSQL status and DATABASE_URL configuration.`,
      );
    }
  }

  async onModuleDestroy(): Promise<void> {
    if (!this.prismaClient) {
      return;
    }

    const client = this.prismaClient;
    this.prismaClient = null;

    await client.$disconnect();
    this.logger.log('Disconnected from PostgreSQL.');
  }
}
