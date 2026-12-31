import path from 'node:path';
import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { AppController } from './app.controller.js';
import { AppService } from './app.service.js';
import { PrismaModule } from './common/prisma/prisma.module.js';
import { validateEnv } from './config/env.validation.js';

// Resolve env files relative to this module (identical depth in src/ and dist/),
// matching apps/api/prisma.config.ts precedence:
// process.env > apps/api/.env > repository-root .env
const ENV_FILE_PATHS = [
  path.resolve(import.meta.dirname, '../.env'),
  path.resolve(import.meta.dirname, '../../../.env'),
];

@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
      cache: true,
      envFilePath: ENV_FILE_PATHS,
      validate: validateEnv,
    }),
    PrismaModule,
  ],
  controllers: [AppController],
  providers: [AppService],
})
export class AppModule {}
