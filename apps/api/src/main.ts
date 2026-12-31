import 'reflect-metadata';
import { Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { NestFactory } from '@nestjs/core';
import { AppModule } from './app.module.js';
import { API_GLOBAL_PREFIX, configureApp, SWAGGER_DOCS_PATH } from './app.setup.js';
import type { AppEnv } from './config/env.validation.js';

async function bootstrap(): Promise<void> {
  const app = await NestFactory.create(AppModule);
  const configService = app.get<ConfigService<AppEnv, true>>(ConfigService);

  const port = configService.get('API_PORT', { infer: true });
  const webOrigin = configService.get('WEB_ORIGIN', { infer: true });

  configureApp(app, webOrigin);

  await app.listen(port);
  Logger.log(`PIXO API listening on http://localhost:${port}/${API_GLOBAL_PREFIX}`, 'Bootstrap');
  Logger.log(
    `Swagger docs available at http://localhost:${port}/${SWAGGER_DOCS_PATH}`,
    'Bootstrap',
  );
}

void bootstrap();
