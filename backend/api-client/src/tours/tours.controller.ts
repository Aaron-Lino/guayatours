import { Body, Controller, Get, Param, Patch, Post, Query, UseGuards } from '@nestjs/common';
import { ToursService } from './tours.service';
import { CreateTourDto } from './dto/create-tour.dto';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { Roles } from '../auth/roles.decorator';
import { RolesGuard } from '../auth/roles.guard';
import { AddStopsDto } from './dto/add-stops.dto';

@Controller('tours')
export class ToursController {
  constructor(private readonly toursService: ToursService) {}

  // ✅ móvil (solo lectura)
  @Get()
  getAll(@Query('active') active?: string) {
    const onlyActive = active === undefined ? true : active === 'true';
    return this.toursService.getAll(onlyActive);
  }

  // ✅ NUEVO: ruta por calles + paradas (Directions desde backend)
  // GET /tours/:id/route
  @Get(':id/route')
  getRoute(@Param('id') id: string) {
    return this.toursService.getRouteByTourId(id);
  }

  @Get(':id')
  getById(@Param('id') id: string) {
    return this.toursService.getById(id);
  }

  // ✅ admin (Thunder / futura app admin)
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('ADMIN', 'SUPERVISOR')
  @Post()
  create(@Body() dto: CreateTourDto) {
    return this.toursService.create(dto);
  }

  @Patch(':id/stops')
  addStops(@Param('id') id: string, @Body() dto: AddStopsDto) {
    return this.toursService.addStops(id, dto.stops);
  }
}
