import { IsEmail, IsOptional, IsString, MinLength } from 'class-validator';

export class RegisterDto {
  @IsOptional() @IsEmail() email?: string;
  @IsOptional() @IsString() phone?: string;
  @IsString() fullName!: string;
  @IsOptional() @IsString() region?: string;
  @IsOptional() @IsString() zone?: string;
  @IsOptional() @IsString() woreda?: string;
  @IsOptional() @IsString() kebele?: string;
  @IsOptional() @IsString() fin?: string;
  @IsOptional() @MinLength(8) password?: string;
}
