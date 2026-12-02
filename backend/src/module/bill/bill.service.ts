import { Injectable, InternalServerErrorException, NotFoundException } from '@nestjs/common';
import { PrismaService } from 'src/prisma/prisma.service';
import { BillDto, UpdateBillDto } from './dto/bill.dto';

@Injectable()
export class BillService {
  constructor(private readonly prisma: PrismaService) {}

  async createBillService(dto: BillDto) {
    try {
      return await this.prisma.bill.create({
        data: dto,
        include: { mechanic: true, customer: true },
      });
    } catch (error: any) {
      throw new InternalServerErrorException('เกิดข้อผิดพลาด: ' + error.message);
    }
  }

  async findAllBillService() {
    try {
      return await this.prisma.bill.findMany(
      {
        include: {mechanic: true, customer: true}, orderBy: {id: 'desc'}
      }
    );
    } catch (error: any) {
      throw new InternalServerErrorException('เกิดข้อผิดพลาด: ' + error.message);
    }
  }

  async findBillByIdService(id: string) {
    try {
      const bill = await this.prisma.bill.findUnique({
        where: { id },
        include: { mechanic: true, customer: true },
      });

      if (!bill) {
        throw new NotFoundException('ไม่พบบิลนี้');
      }

      return bill;
    } catch (error: any) {
      if (error instanceof NotFoundException) throw error;
      throw new InternalServerErrorException('เกิดข้อผิดพลาด: ' + error.message);
    }
  }

  async updateBillService(id: string, dto: UpdateBillDto) {
    try {
      const bill = await this.prisma.bill.findUnique({ where: { id } });

      if (!bill) {
        throw new NotFoundException('ไม่พบบิลนี้');
      }

      let data: UpdateBillDto = { ...dto };

      if (dto.items !== undefined || dto.repairCost !== undefined) {
        const sourceItems = dto.items ?? bill.items;
        const items = sourceItems.map((item: any) => {
          const price = Number(item.price ?? 0);
          const quantity = Number(item.quantity ?? 0);
          return {
            name: item.name,
            price,
            quantity,
            total: price * quantity,
            description: item.description ?? undefined,
          };
        });

        const itemsSubtotal = items.reduce(
          (sum: number, item: any) => sum + Number(item.total ?? 0),
          0,
        );
        const repairCost = Number(dto.repairCost ?? bill.repairCost ?? 0);
        const sumTotal = itemsSubtotal + repairCost;
        const fee = sumTotal * 0.10;

        data = {
          ...data,
          items,
          repairCost,
          fee,
          sumTotal,
        };
      }

      return await this.prisma.bill.update({
        where: { id },
        data,
        include: { mechanic: true, customer: true },
      });
    } catch (error: any) {
      if (error instanceof NotFoundException) throw error;
      throw new InternalServerErrorException('เกิดข้อผิดพลาด: ' + error.message);
    }
  }

  async deleteBillService(id: string) {
    try {
      const bill = await this.prisma.bill.findUnique({ where: { id } });

      if (!bill) {
        throw new NotFoundException('ไม่พบบิลนี้');
      }

      return await this.prisma.bill.delete({
        where: { id },
      });
    } catch (error: any) {
      if (error instanceof NotFoundException) throw error;
      throw new InternalServerErrorException('เกิดข้อผิดพลาด: ' + error.message);
    }
  }
}
