import { Injectable } from '@nestjs/common';

export interface RootResponse {
  name: string;
  status: 'ok';
  docs: string;
}

export interface HealthResponse {
  status: 'ok';
  service: string;
  timestamp: string;
  uptimeSeconds: number;
}

@Injectable()
export class AppService {
  getRoot(): RootResponse {
    return {
      name: 'PIXO API',
      status: 'ok',
      docs: '/docs',
    };
  }

  getHealth(): HealthResponse {
    return {
      status: 'ok',
      service: 'pixo-api',
      timestamp: new Date().toISOString(),
      uptimeSeconds: Math.round(process.uptime()),
    };
  }
}
