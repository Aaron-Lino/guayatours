import { IsOptional, IsString, IsEnum, IsEmail, MinLength } from 'class-validator';


export class UpdateUserDto {
  @IsOptional()
  @IsString()
  name?: string;

  @IsOptional()
  @IsString()
  profileImageUrl?: string;

  // NUEVO
  @IsOptional()
  @IsEmail()
  email?: string;

  // NUEVO
  @IsOptional()
  @MinLength(6)
  password?: string;

  @IsOptional()
  @IsString()
  phoneNumber?: string;
}
