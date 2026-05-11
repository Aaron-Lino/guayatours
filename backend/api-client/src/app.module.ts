import { Module } from '@nestjs/common';
import { AppController } from './app.controller';
import { AppService } from './app.service';
import { ConfigModule } from '@nestjs/config';
import { AuthModule } from './auth/auth.module';
import { PrismaModule } from './prisma/prisma.module';
import { UserModule } from './user/user.module';
import { ToursModule } from './tours/tours.module';
import { HttpModule } from '@nestjs/axios';

@Module({
  imports: [
      PrismaModule, AuthModule,UserModule, HttpModule , ToursModule,
        ConfigModule.forRoot({
      isGlobal: true,
    }),
        AuthModule,
        PrismaModule,
  ],
  controllers: [AppController],
  providers: [AppService],
})
export class AppModule {}
