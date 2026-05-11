import { Controller, Post, Body, Get, UseGuards, Req } from '@nestjs/common';
import { AuthService } from './auth.service';
import { RegisterDto } from './dto/register.dto';
import { LoginDto } from './dto/login.dto';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { PrismaService } from '../prisma/prisma.service';

@Controller('auth')
export class AuthController {
  constructor(
    private authService: AuthService,
    private prisma: PrismaService,
  ) {}

  @Post('register')
  register(@Body() dto: RegisterDto) {
    return this.authService.register(dto);
  }

  @Post('login')
  async login(@Body() dto: LoginDto) {
    return this.authService.login(dto);
  }

  @Post('admin/login')
  async adminLogin(@Body() dto: LoginDto) {
    return this.authService.adminLogin(dto);
  }

  // ✅ FIX: En vez de devolver req.user (solo email/role),
  // consultamos BD y devolvemos TODO.
  @Get('user/profile')
  @UseGuards(JwtAuthGuard)
  async getUserProfile(@Req() req: any) {
    const userId = req.user?.sub ?? req.user?.id;

    if (!userId) {
      // Si esto pasa, tu JwtStrategy no está poniendo "sub".
      return req.user; // al menos para debug no revienta
    }

    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      select: {
        id: true,
        name: true,
        email: true,
        phone: true,
        profileImage: true,
        createdAt: true,
        updatedAt: true,
        tourHistory: true,
        role: {
          select: { name: true, description: true },
        },
      },
    });

    return user ?? req.user;
  }
}
