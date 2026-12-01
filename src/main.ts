import 'reflect-metadata';
import { NestFactory } from '@nestjs/core';
import { AppModule } from './app.module.js';
import express from 'express';
import { join } from 'node:path';

async function bootstrap(): Promise<void> {
  const allowedOrigins = (process.env.CORS_ORIGIN ?? 'https://aa-one-his-demo.vercel.app')
    .split(',').map((value) => value.trim()).filter(Boolean);
  const app = await NestFactory.create(AppModule, {
    cors: { origin: (origin, callback) => {
      const preview = /^https:\/\/aa-one-his-demo-[a-z0-9-]+-aaone-it-solutions\.vercel\.app$/i.test(origin ?? '');
      callback(null, !origin || allowedOrigins.includes(origin) || preview);
    }, methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'], credentials: false },
  });
  app.getHttpAdapter().getInstance().disable('x-powered-by');
  const uiHeaders=(res:any)=>{res.setHeader('X-Content-Type-Options','nosniff');res.setHeader('X-Frame-Options','DENY');res.setHeader('Referrer-Policy','no-referrer');res.setHeader('Permissions-Policy','camera=(), microphone=(), geolocation=()');res.setHeader('Content-Security-Policy',"default-src 'self'; connect-src 'self'; img-src 'self' data:; style-src 'self' 'unsafe-inline'; script-src 'self'; frame-ancestors 'none'; base-uri 'self'; form-action 'self'");};
  app.use(express.static(join(process.cwd(),'prototype'),{index:'index.html',setHeaders:uiHeaders}));
  app.use((_req:any,res:any,next:any)=>{res.setHeader('X-Content-Type-Options','nosniff');res.setHeader('X-Frame-Options','DENY');res.setHeader('Referrer-Policy','no-referrer');res.setHeader('Permissions-Policy','camera=(), microphone=(), geolocation=()');res.setHeader('Content-Security-Policy',"default-src 'none'; frame-ancestors 'none'; base-uri 'none'");res.setHeader('Cache-Control','no-store');next();});
  app.setGlobalPrefix('api/v1');
  app.enableShutdownHooks();
  await app.listen(Number(process.env.PORT ?? 3000), process.env.HOST ?? '127.0.0.1');
}
void bootstrap();
