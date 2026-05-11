import {
  IsArray,
  IsBoolean,
  IsEnum,
  IsNumber,
  IsOptional,
  IsString,
  Min,
  ValidateNested,
} from 'class-validator';
import { Type } from 'class-transformer';
import { TourCategory, StopType } from '@prisma/client';

export class CreateTourStopDto {
  @IsString()
  name: string;

  @IsString()
  description: string;

  @IsNumber()
  latitude: number;

  @IsNumber()
  longitude: number;

  @IsNumber()
  @Min(0)
  estimatedTimeMinutes: number;

  @IsOptional()
  @IsString()
  imageUrl?: string;

  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  attractions?: string[];

  @IsEnum(StopType)
  type: StopType;

  @IsNumber()
  order: number;
}

export class CreateTourDto {
  @IsString()
  name: string;

  @IsString()
  description: string;

  @IsString()
  imageUrl: string;

  @IsNumber()
  rating: number;

  @IsNumber()
  reviews: number;

  @IsNumber()
  @Min(0)
  estimatedTimeMinutes: number;

  @IsNumber()
  price: number;

  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  highlights?: string[];

  @IsOptional()
  @IsBoolean()
  isActive?: boolean;

  @IsEnum(TourCategory)
  category: TourCategory;

  @IsOptional()
  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => CreateTourStopDto)
  stops?: CreateTourStopDto[];
}
