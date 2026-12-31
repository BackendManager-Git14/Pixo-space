import { type INestApplication, ValidationPipe } from '@nestjs/common';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import { HttpExceptionFilter } from './common/filters/http-exception.filter.js';
import { requestIdMiddleware } from './common/middleware/request-id.middleware.js';

export const API_GLOBAL_PREFIX = 'api/v1';
export const SWAGGER_DOCS_PATH = 'docs';

/**
 * Shared NestJS application configuration used by both production bootstrap
 * and HTTP-level integration tests.
 */
export function configureApp(app: INestApplication, webOrigin: string): void {
  // Assign and echo a safe request/correlation ID before routing or error handling.
  app.use(requestIdMiddleware);

  app.enableCors({
    origin: webOrigin,
    credentials: true,
  });

  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      forbidNonWhitelisted: true,
      transform: true,
    }),
  );

  app.useGlobalFilters(new HttpExceptionFilter());
  app.setGlobalPrefix(API_GLOBAL_PREFIX);
  app.enableShutdownHooks();

  // OpenAPI/Swagger UI remains at /docs (outside the /api/v1 prefix).
  const swaggerConfig = new DocumentBuilder()
    .setTitle('PIXO API')
    .setDescription('PIXO platform backend API (version 1).')
    .setVersion('0.1.0')
    .build();
  const document = SwaggerModule.createDocument(app, swaggerConfig);
  SwaggerModule.setup(SWAGGER_DOCS_PATH, app, document);
}
