import { Body, Controller, Get, Module, Param, Patch, Query, UseGuards } from '@nestjs/common';
import { AccountStatus, Role } from '@prisma/client';
import { IsEnum, IsOptional } from 'class-validator';
import { PaginationDto } from '../../common/dto/pagination.dto';
import { Roles } from '../../common/decorators/roles.decorator';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { PrismaService } from '../../prisma/prisma.service';

class UserAdminDto {
  @IsOptional() @IsEnum(AccountStatus) accountStatus?: AccountStatus;
  @IsOptional() roles?: Role[];
}

const ADMIN_ROLES = [
  Role.SUPER_ADMINISTRATOR,
  Role.REGIONAL_ADMINISTRATOR,
  Role.GOVERNMENT_AUTHORITY,
] as const;

@Controller('admin')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(...ADMIN_ROLES)
class AdminController {
  constructor(private readonly prisma: PrismaService) {}

  @Get('users')
  users(@Query() page: PaginationDto) {
    const skip = (page.page - 1) * page.limit;
    return this.prisma.user.findMany({
      skip,
      take: page.limit,
      orderBy: { createdAt: 'desc' },
      select: {
        id: true,
        email: true,
        phone: true,
        fullName: true,
        region: true,
        roles: true,
        accountStatus: true,
        verificationStatus: true,
        createdAt: true,
      },
    });
  }

  @Patch('users/:id')
  @Roles(Role.SUPER_ADMINISTRATOR)
  updateUser(@Param('id') id: string, @Body() dto: UserAdminDto) {
    return this.prisma.user.update({ where: { id }, data: dto });
  }

  @Get('audit-logs')
  auditLogs(@Query() page: PaginationDto) {
    const skip = (page.page - 1) * page.limit;
    return this.prisma.auditLog.findMany({
      skip,
      take: page.limit,
      orderBy: { createdAt: 'desc' },
    });
  }

  @Get('moderation-queue')
  moderationQueue() {
    return this.prisma.report.findMany({
      where: { status: { in: ['SUBMITTED', 'UNDER_REVIEW'] } },
      orderBy: { createdAt: 'asc' },
      include: { media: true },
    });
  }

  @Get('sos')
  activeSos() {
    return this.prisma.sosEvent.findMany({
      where: { status: 'ACTIVE' },
      orderBy: { createdAt: 'desc' },
      include: { user: { select: { id: true, fullName: true, phone: true, region: true } } },
    });
  }

  @Patch('sos/:id/resolve')
  resolveSos(@Param('id') id: string) {
    return this.prisma.sosEvent.update({
      where: { id },
      data: { status: 'RESOLVED', resolvedAt: new Date() },
    });
  }

  @Get('alerts')
  alerts(@Query() page: PaginationDto) {
    const skip = (page.page - 1) * page.limit;
    return this.prisma.alert.findMany({
      skip,
      take: page.limit,
      orderBy: { createdAt: 'desc' },
    });
  }
}

@Module({ controllers: [AdminController] })
export class AdminModule {}
