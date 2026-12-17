import { setTimeout as delay } from 'node:timers/promises';
import {
  Controller,
  Get,
  Header,
  ServiceUnavailableException,
} from '@nestjs/common';
import { SkipThrottle } from '@nestjs/throttler';
import { PrismaService } from './database/prisma/prisma.service';
import { PrismaTenantService } from './database/prisma/prisma-tenant.service';

@Controller()
export class HealthController {
  private databaseCheck?: Promise<unknown>;

  constructor(
    private readonly prisma: PrismaService,
    private readonly prismaTenant: PrismaTenantService,
  ) {}

  @Get('health')
  @SkipThrottle()
  health() {
    return { status: 'ok' };
  }

  @Get('ready')
  @SkipThrottle()
  @Header('Cache-Control', 'no-store')
  async ready() {
    const deadline = new AbortController();
    try {
      this.databaseCheck ??= Promise.all([
        this.prisma.$queryRaw`SELECT 1`,
        this.prismaTenant.checkConfiguredConnections(),
      ]).finally(() => {
        this.databaseCheck = undefined;
      });
      await Promise.race([
        this.databaseCheck,
        delay(2_000, undefined, { signal: deadline.signal, ref: false }).then(
          () => {
            throw new Error('Database readiness check timed out');
          },
        ),
      ]);
      return { status: 'ok' };
    } catch {
      throw new ServiceUnavailableException({ status: 'unavailable' });
    } finally {
      deadline.abort();
    }
  }
}
