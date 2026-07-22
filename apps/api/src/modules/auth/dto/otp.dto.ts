import { IsString, Length } from 'class-validator';

export class RequestOtpDto {
  @IsString() destination!: string;
  @IsString() purpose!: string;
}

export class VerifyOtpDto extends RequestOtpDto {
  @IsString() @Length(6, 6) code!: string;
}
