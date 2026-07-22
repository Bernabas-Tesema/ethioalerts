import { Body, Controller, Get, Module, NotFoundException, BadRequestException, Param, Patch, Post, UseGuards } from '@nestjs/common';
import { AlertStatus, Role } from '@prisma/client';
import { IsOptional, IsString } from 'class-validator';
import { CurrentUser, AuthenticatedUser } from '../../common/decorators/current-user.decorator';
import { Roles } from '../../common/decorators/roles.decorator';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { PrismaService } from '../../prisma/prisma.service';

class NotesDto {
  @IsOptional()
  @IsString()
  notes?: string;
}

@Controller('verification')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(Role.GOVERNMENT_AUTHORITY, Role.REGIONAL_ADMINISTRATOR, Role.SUPER_ADMINISTRATOR)
class VerificationController {
  constructor(private readonly prisma: PrismaService) {}

  @Patch('alerts/:id/verify')
  async verifyAlert(
    @Param('id') id: string,
    @Body() dto: NotesDto,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    const existing = await this.prisma.alert.findUnique({ where: { id } });
    if (!existing) throw new NotFoundException('Alert not found');
    if (existing.status !== AlertStatus.PENDING_VERIFICATION) {
      throw new BadRequestException(
        'Only alerts pending verification can be verified. Submit the draft first.',
      );
    }

    const alert = await this.prisma.alert.update({
      where: { id },
      data: {
        status: AlertStatus.VERIFIED,
        verifiedById: user.sub,
        verificationBadge: 'Verified',
      },
    });
    await this.log('alert', id, 'VERIFIED', user.sub, dto.notes || 'Verified');
    return alert;
  }

  @Patch('reports/:id/verify')
  async verifyReport(
    @Param('id') id: string,
    @Body() dto: NotesDto,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    const report = await this.prisma.report.update({
      where: { id },
      data: { status: 'VERIFIED' },
    });
    await this.log('report', id, 'VERIFIED', user.sub, dto.notes || 'Verified');
    return report;
  }

  @Get('trusted-reporters')
  listTrusted() {
    return this.prisma.trustedReporter.findMany({ include: { user: true } });
  }

  @Post('trusted-reporters/:userId')
  async trust(
    @Param('userId') userId: string,
    @Body('organizationName') organizationName: string,
    @Body('organizationType') organizationType: string,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    return this.prisma.trustedReporter.upsert({
      where: { userId },
      create: { userId, organizationName, organizationType, verifiedById: user.sub },
      update: { organizationName, organizationType, verifiedById: user.sub },
    });
  }

  private log(entityType: string, entityId: string, action: string, actorId: string, notes: string) {
    return this.prisma.verificationLog.create({
      data: { entityType, entityId, action, actorId, notes },
    });
  }
}

@Module({ controllers: [VerificationController] })
export class VerificationModule {}
