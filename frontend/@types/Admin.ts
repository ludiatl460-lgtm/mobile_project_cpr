import {User} from "@/@types/User";
export interface Admin {
   id?: string;
   name: string;
   lastname?: string;
   gender: string;
   contact: string;
   email: string;
   userId?: string
   user?: User;
}