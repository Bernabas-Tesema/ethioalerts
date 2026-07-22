import { Body, Controller, Delete, Get, Module, Param, Patch, Post, UseGuards } from '@nestjs/common';
import { AlertSeverity, BloodRequestStatus, Role } from '@prisma/client';
import { IsDateString, IsEnum, IsNumber, IsOptional, IsString } from 'class-validator';
import { CurrentUser, AuthenticatedUser } from '../../common/decorators/current-user.decorator';
import { Roles } from '../../common/decorators/roles.decorator';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { PrismaService } from '../../prisma/prisma.service';
class BloodRequestDto { @IsString() bloodType!: string; @IsNumber() unitsNeeded!: number; @IsEnum(AlertSeverity) urgency!: AlertSeverity; @IsNumber() lat!: number; @IsNumber() lng!: number; @IsDateString() expiresAt!: string; @IsOptional() @IsString() notes?: string; }
@Controller('hospitals/blood-requests')
class HospitalsController {
  constructor(private readonly prisma: PrismaService) {}
  @Get() list() { return this.prisma.bloodRequest.findMany({ where: { status: 'OPEN', expiresAt: { gt: new Date() } }, orderBy: { createdAt: 'desc' } }); }
  @Post() @UseGuards(JwtAuthGuard, RolesGuard) @Roles(Role.HOSPITAL, Role.SUPER_ADMINISTRATOR) create(@Body() dto: BloodRequestDto, @CurrentUser() user: AuthenticatedUser) { return this.prisma.bloodRequest.create({ data: { ...dto, expiresAt: new Date(dto.expiresAt), hospitalUserId: user.sub } }); }
  @Patch(':id') @UseGuards(JwtAuthGuard, RolesGuard) @Roles(Role.HOSPITAL, Role.SUPER_ADMINISTRATOR) update(@Param('id') id: string, @Body('status') status: BloodRequestStatus, @CurrentUser() user: AuthenticatedUser) { return this.prisma.bloodRequest.updateMany({ where: { id, hospitalUserId: user.sub }, data: { status } }); }
  @Delete(':id') @UseGuards(JwtAuthGuard, RolesGuard) @Roles(Role.HOSPITAL, Role.SUPER_ADMINISTRATOR) remove(@Param('id') id: string, @CurrentUser() user: AuthenticatedUser) { return this.prisma.bloodRequest.updateMany({ where: { id, hospitalUserId: user.sub }, data: { status: 'CANCELLED' } }); }
}
@Module({ controllers: [HospitalsController] }) export class HospitalsModule {}
