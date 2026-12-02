import { Type } from 'class-transformer';
import {
  IsArray,
  IsBoolean,
  IsEnum,
  IsNotEmpty,
  IsNumber,
  IsOptional,
  IsString,
  Min,
  ArrayMaxSize,
  ValidateNested,
} from 'class-validator';
import { BillStatus } from '@prisma/client';

export class ObjectItemDto {
  @IsString()
  @IsNotEmpty()
  name: string;

  @IsNumber()
  @Min(0)
  price: number;

  @IsNumber()
  @Min(0)
  quantity: number;

  @IsNumber()
  @Min(0)
  total: number;

  @IsOptional()
  @IsString()
  description?: string;
}

export class BillDto {
  @IsOptional()
  @IsString()
  mechanicId?: string;

  @IsOptional()
  @IsString()
  customerId?: string;

  @IsEnum(BillStatus)
  @IsNotEmpty()
  status: BillStatus;

  @IsString()
  @IsNotEmpty()
  address: string;

  @IsString()
  @IsNotEmpty()
  location: string;

  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => ObjectItemDto)
  items: ObjectItemDto[];

  @IsNumber()
  @Min(0)
  repairCost: number;

  @IsNumber()
  @Min(0)
  fee: number;

  @IsNumber()
  @Min(0)
  sumTotal: number;

  @IsBoolean()
  @IsNotEmpty()
  isPaid: boolean;

  @IsOptional()
  @IsString()
  @IsNotEmpty()
  description?: string;

  @IsOptional()
  @IsArray()
  @ArrayMaxSize(10)
  @IsString({ each: true })
  problemImages?: string[];
}

export class UpdateBillDto {
  @IsOptional()
  @IsString()
  mechanicId?: string;

  @IsOptional()
  @IsString()
  customerId?: string;

  @IsOptional()
  @IsEnum(BillStatus)
  status?: BillStatus;

  @IsOptional()
  @IsString()
  @IsNotEmpty()
  address?: string;

  @IsOptional()
  @IsString()
  @IsNotEmpty()
  location?: string;

  @IsOptional()
  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => ObjectItemDto)
  items?: ObjectItemDto[];

  @IsOptional()
  @IsNumber()
  @Min(0)
  repairCost?: number;

  @IsOptional()
  @IsNumber()
  @Min(0)
  fee?: number;

  @IsOptional()
  @IsNumber()
  @Min(0)
  sumTotal?: number;

  @IsOptional()
  @IsBoolean()
  isPaid?: boolean;

  @IsOptional()
  @IsString()
  description?: string;

  @IsOptional()
  @IsArray()
  @ArrayMaxSize(10)
  @IsString({ each: true })
  problemImages?: string[];
}
