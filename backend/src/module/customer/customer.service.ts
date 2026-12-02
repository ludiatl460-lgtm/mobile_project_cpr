import { Injectable, InternalServerErrorException, NotFoundException } from "@nestjs/common";
import { Prisma } from "@prisma/client";
import { PrismaService } from "src/prisma/prisma.service";
import { CustomerDto } from "./dto/customer.dto";

@Injectable()
export class CustomerService {
         constructor(private prisma: PrismaService){}
         async findAllCustomerService(){
           try {
                return await this.prisma.customer.findMany();  
           } catch (e: any) {
              console.error(e);
              throw new InternalServerErrorException("Server error", e)
           }
         }

         async findCustomerByIdService(id: string){
                  try {
                     return await this.prisma.customer.findUnique({where: {id: id}});   
                  } catch (error: any) {
                     console.error(error);
                     throw new InternalServerErrorException("Server error", error); 
                  }
         }
         async createCustomerService(dto: CustomerDto){
            try {
                  const data: Prisma.CustomerUncheckedCreateInput = {
                    name: dto.name!,
                    lastname: dto.lastname!,
                    gender: dto.gender!,
                    contact: dto.contact!,
                    ...(dto.email !== undefined ? { email: dto.email } : {}),
                    ...(dto.userId !== undefined ? { userId: dto.userId } : {}),
                    ...(dto.profile !== undefined ? { profile: dto.profile } : {}),
                  };
                  return await this.prisma.customer.create({ data });
            } catch (error: any) {
                  console.error();
                  throw new InternalServerErrorException("Server error", error);
            }
         }

         async updateCustomerService(id: string, dto: Partial<CustomerDto>){
             try {
                  const data: Prisma.CustomerUncheckedUpdateInput = {
                    ...(dto.name !== undefined ? { name: dto.name } : {}),
                    ...(dto.lastname !== undefined ? { lastname: dto.lastname } : {}),
                    ...(dto.gender !== undefined ? { gender: dto.gender } : {}),
                    ...(dto.contact !== undefined ? { contact: dto.contact } : {}),
                    ...(dto.email !== undefined ? { email: dto.email } : {}),
                    ...(dto.userId !== undefined ? { userId: dto.userId } : {}),
                    ...(dto.profile !== undefined ? { profile: dto.profile } : {}),
                  };
                  return await this.prisma.customer.update({data, where: {id: id}});
             } catch (error: any) {
                  console.error();
                  throw new InternalServerErrorException("Server error", error);
             }
         }

         async deleteCustomer(id: string) {
            try {
                  return await this.prisma.customer.delete({where: {id}});
            } catch (error: any) {
                  console.error();
                  throw new InternalServerErrorException("Server error", error);
            }
         }
}