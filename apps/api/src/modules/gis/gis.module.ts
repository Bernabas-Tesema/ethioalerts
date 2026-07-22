import { Body, Controller, Get, Module, Post, Query } from '@nestjs/common';
import { IsNumber, IsOptional, IsString } from 'class-validator';
import { PrismaService } from '../../prisma/prisma.service';

class PointDto { @IsNumber() lat!: number; @IsNumber() lng!: number; @IsOptional() @IsString() region?: string; }
@Controller('gis')
class GisController {
  constructor(private readonly prisma: PrismaService) {}
  @Get('nearby') nearby(@Query('lat') lat: string, @Query('lng') lng: string) {
    return this.prisma.emergencyResource.findMany({ where: { isActive: true }, take: 100 }).then((items) => items.map((item) => ({ ...item, distanceKm: haversine(+lat, +lng, item.lat, item.lng) })).sort((a, b) => a.distanceKm - b.distanceKm));
  }
  @Post('contains-point') containsPoint(@Body() dto: PointDto) { return { contains: false, point: dto, message: 'Polygon containment is unavailable until zones are configured' }; }
  @Get('danger-zones') dangerZones(@Query('region') region?: string) { return this.prisma.alert.findMany({ where: { status: 'PUBLISHED', severity: { in: ['HIGH', 'CRITICAL'] }, ...(region ? { region } : {}) }, orderBy: { publishedAt: 'desc' } }); }
}
function haversine(a: number, b: number, c: number, d: number) { const r = Math.PI / 180; return 12742 * Math.asin(Math.sqrt(Math.sin((c - a) * r / 2) ** 2 + Math.cos(a * r) * Math.cos(c * r) * Math.sin((d - b) * r / 2) ** 2)); }
@Module({ controllers: [GisController] }) export class GisModule {}
