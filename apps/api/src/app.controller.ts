import { Controller, Get } from '@nestjs/common';
import { ApiOkResponse, ApiOperation, ApiTags } from '@nestjs/swagger';
import { AppService, type HealthResponse, type RootResponse } from './app.service.js';

@ApiTags('system')
@Controller()
export class AppController {
  constructor(private readonly appService: AppService) {}

  @Get()
  @ApiOperation({ summary: 'API identity endpoint' })
  @ApiOkResponse({ description: 'PIXO API foundation metadata.' })
  getRoot(): RootResponse {
    return this.appService.getRoot();
  }

  @Get('health')
  @ApiOperation({ summary: 'Service health check' })
  @ApiOkResponse({ description: 'Service is running.' })
  getHealth(): HealthResponse {
    return this.appService.getHealth();
  }
}
