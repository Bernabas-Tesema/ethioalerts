import { Body, Controller, Get, Module, Param, Patch, Post, UseGuards } from '@nestjs/common';
import { IsInt, IsOptional, IsString } from 'class-validator';
import { CurrentUser, AuthenticatedUser } from '../../common/decorators/current-user.decorator';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { PrismaService } from '../../prisma/prisma.service';
class MissingPersonDto { @IsString() fullName!: string; @IsOptional() @IsInt() age?: number; @IsOptional() @IsString() gender?: string; @IsOptional() @IsString() description?: string; @IsOptional() @IsString() lastSeenRegion?: string; @IsOptional() @IsString() photoUrl?: string; }
@Controller('missing-persons') @UseGuards(JwtAuthGuard)
class MissingPersonsController {
  constructor(private readonly prisma: PrismaService) {}
  @Get() list() { return this.prisma.missingPerson.findMany({ where: { status: 'OPEN' }, orderBy: { createdAt: 'desc' } }); }
  @Post() create(@Body() dto: MissingPersonDto, @CurrentUser() user: AuthenticatedUser) { return this.prisma.missingPerson.create({ data: { ...dto, reportedById: user.sub } }); }
  @Patch(':id') update(@Param('id') id: string, @Body() dto: Partial<MissingPersonDto>, @CurrentUser() user: AuthenticatedUser) { return this.prisma.missingPerson.updateMany({ where: { id, reportedById: user.sub }, data: dto }); }
}
@Module({ controllers: [MissingPersonsController] }) export class MissingPersonsModule {}
