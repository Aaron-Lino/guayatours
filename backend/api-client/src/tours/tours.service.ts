import {
  Injectable,
  NotFoundException,
  BadRequestException,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateTourDto } from './dto/create-tour.dto';
import { HttpService } from '@nestjs/axios';
import { firstValueFrom } from 'rxjs';

type DirectionsResponse = {
  status: string;
  error_message?: string;
  routes?: Array<{
    overview_polyline?: { points: string };
  }>;
};

type RouteCacheEntry = {
  createdAt: number;
  stopsSignature: string;
  encodedPolyline: string;
};

@Injectable()
export class ToursService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly http: HttpService,
  ) {}

  // ==========
  // Cache + candado manual (para evitar cargos por error)
  // ==========
  private readonly routeCache = new Map<string, RouteCacheEntry>();

  private googleCallsWindowStart = Date.now();
  private googleCallsInWindow = 0;

  private readonly WINDOW_MS = 60 * 60 * 1000; // 1 hora
  private readonly MAX_GOOGLE_CALLS_PER_WINDOW = 5; // ultra conservador para demo

  private toApi(t: any) {
    return {
      id: t.id,
      name: t.name,
      description: t.description,
      imageUrl: t.imageUrl,
      stops: (t.stops ?? []).map((s: any) => ({
        id: s.id,
        name: s.name,
        description: s.description,
        latitude: s.latitude,
        longitude: s.longitude,
        estimatedTimeMinutes: s.estimatedTimeMinutes,
        imageUrl: s.imageUrl,
        attractions: s.attractions,
        type: s.type,
        order: s.order,
      })),
      rating: t.rating,
      reviews: t.reviews,
      estimatedTimeMinutes: t.estimatedTimeMinutes,
      price: t.price,
      highlights: t.highlights,
      isActive: t.isActive,
      createdAt: t.createdAt,
      updatedAt: t.updatedAt,
      category: t.category,
    };
  }

  async getAll(onlyActive: boolean) {
    const tours = await this.prisma.tour.findMany({
      where: onlyActive ? { isActive: true } : undefined,
      orderBy: { createdAt: 'desc' },
      include: { stops: { orderBy: { order: 'asc' } } },
    });

    return tours.map((t) => this.toApi(t));
  }

  async getById(id: string) {
    const t = await this.prisma.tour.findUnique({
      where: { id },
      include: { stops: { orderBy: { order: 'asc' } } },
    });

    if (!t) throw new NotFoundException('Tour no encontrado');
    return this.toApi(t);
  }

  async create(dto: CreateTourDto) {
    const t = await this.prisma.tour.create({
      data: {
        name: dto.name,
        description: dto.description,
        imageUrl: dto.imageUrl,
        rating: dto.rating,
        reviews: dto.reviews,
        estimatedTimeMinutes: dto.estimatedTimeMinutes,
        price: dto.price,
        highlights: dto.highlights ?? [],
        isActive: dto.isActive ?? true,
        category: dto.category,
        stops: dto.stops?.length
          ? {
              create: dto.stops.map((s) => ({
                name: s.name,
                description: s.description,
                latitude: s.latitude,
                longitude: s.longitude,
                estimatedTimeMinutes: s.estimatedTimeMinutes,
                imageUrl: s.imageUrl ?? null,
                attractions: s.attractions ?? [],
                type: s.type,
                order: s.order,
              })),
            }
          : undefined,
      },
      include: { stops: { orderBy: { order: 'asc' } } },
    });

    return this.toApi(t);
  }

  // =========================================================
  // NUEVO: Obtener ruta por calles (Directions) + cache
  // Endpoint recomendado: GET /tours/:id/route
  // =========================================================
  async getRouteByTourId(id: string) {
    const t = await this.prisma.tour.findUnique({
      where: { id },
      include: { stops: { orderBy: { order: 'asc' } } },
    });

    if (!t) throw new NotFoundException('Tour no encontrado');

    const tourApi = this.toApi(t);
    const stops = tourApi.stops ?? [];

    if (stops.length < 2) {
      throw new BadRequestException(
        'Se necesitan al menos 2 paradas para trazar una ruta',
      );
    }

    // Firma para cache: cambia si cambian coordenadas u orden
    const stopsSignature = this.buildStopsSignature(stops);

    const cacheKey = `tour:${id}:route`;
    const cached = this.routeCache.get(cacheKey);

    if (cached && cached.stopsSignature === stopsSignature) {
      return {
        tourId: id,
        stops,
        encodedPolyline: cached.encodedPolyline,
        cached: true,
      };
    }

    // Construir origin/destination/waypoints en formato lat,lng
    const origin = `${stops[0].latitude},${stops[0].longitude}`;
    const destination = `${stops[stops.length - 1].latitude},${
      stops[stops.length - 1].longitude
    }`;
    const waypoints = stops
      .slice(1, -1)
      .map((s: any) => `${s.latitude},${s.longitude}`);

    const encodedPolyline = await this.callDirectionsApiWithManualLimit(
      origin,
      destination,
      waypoints,
    );

    this.routeCache.set(cacheKey, {
      createdAt: Date.now(),
      stopsSignature,
      encodedPolyline,
    });

    return {
      tourId: id,
      stops,
      encodedPolyline,
      cached: false,
    };
  }

  private buildStopsSignature(stops: any[]): string {
    // toFixed para evitar cambios por floats raros
    return stops
      .map(
        (s) =>
          `${s.order}:${Number(s.latitude).toFixed(6)},${Number(
            s.longitude,
          ).toFixed(6)}`,
      )
      .join('|');
  }

  private async callDirectionsApiWithManualLimit(
    origin: string,
    destination: string,
    waypoints: string[],
  ): Promise<string> {
    // Reset ventana si ya pasó 1 hora
    const now = Date.now();
    if (now - this.googleCallsWindowStart > this.WINDOW_MS) {
      this.googleCallsWindowStart = now;
      this.googleCallsInWindow = 0;
    }

    // Candado manual: evita gasto por bug/polling
    if (this.googleCallsInWindow >= this.MAX_GOOGLE_CALLS_PER_WINDOW) {
      throw new BadRequestException(
        `Límite demo alcanzado: Directions bloqueado (max ${this.MAX_GOOGLE_CALLS_PER_WINDOW}/hora). Usa cache.`,
      );
    }

    const apiKey = process.env.GOOGLE_MAPS_API_KEY;
    if (!apiKey) {
      throw new BadRequestException('Falta GOOGLE_MAPS_API_KEY en tu .env');
    }

    const params: Record<string, string> = {
      origin,
      destination,
      key: apiKey,
      mode: 'driving',
      language: process.env.GOOGLE_MAPS_LANGUAGE ?? 'es',
      region: process.env.GOOGLE_MAPS_REGION ?? 'EC',
    };

    // OJO: NO usamos optimize:true porque tu orden de paradas es fijo
    if (waypoints.length) {
      params.waypoints = waypoints.join('|');
    }

    const url = 'https://maps.googleapis.com/maps/api/directions/json';

    this.googleCallsInWindow++;

    const { data } = await firstValueFrom(
      this.http.get<DirectionsResponse>(url, { params }),
    );

    if (data.status !== 'OK') {
      const msg = data.error_message
        ? `${data.status}: ${data.error_message}`
        : data.status;
      throw new BadRequestException(`Directions API falló -> ${msg}`);
    }

    const points = data.routes?.[0]?.overview_polyline?.points;
    if (!points) {
      throw new BadRequestException(
        'Directions API no devolvió overview_polyline.points',
      );
    }

    return points;
  }
  async addStops(tourId: string, stops: any[]) {
  const existing = await this.prisma.tour.findUnique({
    where: { id: tourId },
  });
  if (!existing) throw new NotFoundException('Tour no encontrado');

  if (!Array.isArray(stops) || stops.length < 2) {
    throw new BadRequestException('Debes enviar al menos 2 paradas');
  }

  // createMany -> rápido para demo
  // OJO: tu schema exige description y estimatedTimeMinutes (no son opcionales)
  await this.prisma.tourStop.createMany({
    data: stops.map((s) => ({
      tourId,
      name: s.name,
      description: s.description ?? 'Parada',
      latitude: Number(s.latitude),
      longitude: Number(s.longitude),
      estimatedTimeMinutes: Number(s.estimatedTimeMinutes ?? 10),
      imageUrl: s.imageUrl ?? null,
      attractions: s.attractions ?? [],
      type: s.type ?? 'attraction', // ✅ enum StopType
      order: Number(s.order),
    })),
    // Con @@unique([tourId, order]) esto evita reventar si repites órdenes
    skipDuplicates: true,
  });

  // Devuelve el tour actualizado con paradas ordenadas
  const t = await this.prisma.tour.findUnique({
    where: { id: tourId },
    include: { stops: { orderBy: { order: 'asc' } } },
  });

  if (!t) throw new NotFoundException('Tour no encontrado');
  return this.toApi(t);
}

}
