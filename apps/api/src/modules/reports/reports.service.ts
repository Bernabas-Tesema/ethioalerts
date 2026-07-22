import { Body, Controller, Injectable, Param, Patch, Post, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { AlertCategory, AlertSeverity, Role } from '@prisma/client';
import { IsArray, IsBoolean, IsEnum, IsNumber, IsOptional, IsString } from 'class-validator';
import { PrismaService } from '../../prisma/prisma.service';
import { CurrentUser, JwtAuthGuard, Roles, RolesGuard } from '../../common/auth';

class ReportDto {
  @IsString() description!: string;
  @IsEnum(AlertCategory) category!: AlertCategory;
  @IsEnum(AlertSeverity) severity!: AlertSeverity;
  @IsNumber() lat!: number;
  @IsNumber() lng!: number;
  @IsOptional() @IsBoolean() anonymous?: boolean;
  @IsOptional() @IsArray() media?: { url: string; mimeType: string; kind: 'PHOTO' | 'VIDEO' }[];
}

@Injectable()
export class ReportsService {
  constructor(private p: PrismaService) {}

  create(d: ReportDto, u: any) {
    const { media = [], ...r } = d;
    return this.p.report.create({
      data: {
        ...r,
        reporterId: d.anonymous ? undefined : u.sub,
        media: { create: media },
      },
      include: { media: true },
    });
  }

  moderate(id: string, status: 'VERIFIED' | 'REJECTED' | 'ESCALATED') {
    return this.p.report.update({ where: { id }, data: { status } });
  }
}

@ApiTags('reports')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('reports')
export class ReportsController {
  constructor(private s: ReportsService) {}

  @Post()
  create(@Body() d: ReportDto, @CurrentUser() u: any) {
    return this.s.create(d, u);
  }

  @Patch(':id/:action')
  @UseGuards(RolesGuard)
  @Roles(
    Role.VERIFIED_REPORTER,
    Role.GOVERNMENT_AUTHORITY,
    Role.REGIONAL_ADMINISTRATOR,
    Role.SUPER_ADMINISTRATOR,
  )
  moderate(@Param('id') id: string, @Param('action') a: string) {
    return this.s.moderate(id, a.toUpperCase() as 'VERIFIED' | 'REJECTED' | 'ESCALATED');
  }
}
