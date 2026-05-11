import { Type } from 'class-transformer';
import {
  IsArray,
  IsEnum,
  IsInt,
  IsNumber,
  IsOptional,
  IsString,
  ValidateNested,
} from 'class-validator';

enum StopType {
  attraction = 'attraction',
  restaurant = 'restaurant',
  viewpoint = 'viewpoint',
  museum = 'museum',
  park = 'park',
  monument = 'monument',
  market = 'market',
  church = 'church',
}

class StopInputDto {
  @IsString()
  name: string;

  @IsString()
  description: string;

  @IsNumber()
  latitude: number;

  @IsNumber()
  longitude: number;

  @IsInt()
  estimatedTimeMinutes: number;

  @IsOptional()
  @IsString()
  imageUrl?: string;

  @IsOptional()
  attractions?: string[];

  @IsOptional()
  @IsEnum(StopType)
  type?: StopType;

  @IsInt()
  order: number;
}

export class AddStopsDto {
  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => StopInputDto)
  stops: StopInputDto[];
}
