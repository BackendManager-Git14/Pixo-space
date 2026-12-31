import { Module } from '@nestjs/common';
import { PrismaService } from './prisma.service.js';

/**
 * Explicit shared database module exporting PrismaService.
 * Intentionally NOT decorated with @Global() so module dependencies stay explicit.
 */
@Module({
  providers: [PrismaService],
  exports: [PrismaService],
})
export class PrismaModule {}
