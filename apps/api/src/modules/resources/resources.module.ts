import { Body, Controller, Get, Injectable, Module, Post, Query, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { Role } from '@prisma/client';
import { PrismaService } from '../../prisma/prisma.service';
import { JwtAuthGuard, Roles, RolesGuard } from '../../common/auth';

@Injectable()
export class ResourcesService {
  constructor(private readonly prisma: PrismaService) {}

  create(data: any) {
    return this.prisma.emergencyResource.create({ data });
  }

  list() {
    return this.prisma.emergencyResource.findMany({
      where: { isActive: true },
      orderBy: { name: 'asc' },
    });
  }

  async nearby(lat: number, lng: number, km = 20) {
    const all = await this.list();
    return all
      .map((item) => ({ ...item, distanceKm: this.distance(lat, lng, item.lat, item.lng) }))
      .filter((item) => item.distanceKm <= km)
      .sort((a, b) => a.distanceKm - b.distanceKm);
  }

  private distance(a: number, b: number, c: number, d: number) {
    const r = Math.PI / 180;
    return (
      12742 *
      Math.asin(
        Math.sqrt(
          Math.sin(((c - a) * r) / 2) ** 2 +
            Math.cos(a * r) * Math.cos(c * r) * Math.sin(((d - b) * r) / 2) ** 2,
        ),
      )
    );
  }
}

@ApiTags('resources')
@Controller('resources')
export class ResourcesController {
  constructor(private readonly resources: ResourcesService) {}

  @Get()
  list() {
    return this.resources.list();
  }

  @Get('nearby')
  nearby(
    @Query('lat') lat: string,
    @Query('lng') lng: string,
    @Query('km') km?: string,
  ) {
    return this.resources.nearby(+lat, +lng, km ? +km : 20);
  }

  @Post()
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.REGIONAL_ADMINISTRATOR, Role.SUPER_ADMINISTRATOR, Role.GOVERNMENT_AUTHORITY)
  create(@Body() body: any) {
    return this.resources.create(body);
  }
}

@Module({
  controllers: [ResourcesController],
  providers: [ResourcesService],
  exports: [ResourcesService],
})
export class ResourcesModule {}
