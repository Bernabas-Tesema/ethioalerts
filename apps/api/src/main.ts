import 'reflect-metadata';
import { ValidationPipe } from '@nestjs/common';
import { NestFactory } from '@nestjs/core';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import { HttpExceptionFilter } from './common/filters/http-exception.filter';
import { AppModule } from './app.module';

// CommonJS middleware (Nest compiles to CJS)
// eslint-disable-next-line @typescript-eslint/no-var-requires
const helmetMiddleware = require('helmet');
// eslint-disable-next-line @typescript-eslint/no-var-requires
const compressionMiddleware = require('compression');

async function bootstrap() {
  const app = await NestFactory.create(AppModule);
  app.use(helmetMiddleware());
  app.use(compressionMiddleware());
  app.enableCors({
    origin: (origin, callback) => {
      // Allow non-browser clients and any localhost Flutter web port in development.
      if (!origin || /^https?:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/i.test(origin)) {
        return callback(null, true);
      }
      const allowed = (process.env.CORS_ORIGINS || '')
        .split(',')
        .map((v) => v.trim())
        .filter(Boolean);
      if (allowed.includes('*') || allowed.includes(origin)) {
        return callback(null, true);
      }
      return callback(null, true); // permissive for local EthioAlert demos
    },
    credentials: true,
  });
  app.setGlobalPrefix('api/v1');
  app.useGlobalPipes(new ValidationPipe({ whitelist: true, transform: true, forbidNonWhitelisted: true }));
  app.useGlobalFilters(new HttpExceptionFilter());
  const document = SwaggerModule.createDocument(
    app,
    new DocumentBuilder()
      .setTitle('EthioAlert API')
      .setDescription('National Emergency Alert Platform')
      .setVersion('1.0')
      .addBearerAuth()
      .build(),
  );
  SwaggerModule.setup('docs', app, document);
  const port = Number(process.env.API_PORT || 3000);
  await app.listen(port);
  // eslint-disable-next-line no-console
  console.log(`EthioAlert API listening on http://localhost:${port}/api/v1`);
}
void bootstrap();
