import { Admin } from "@/@types/Admin";
import { User } from "@/@types/User";
import { getAllAdmin, createAdmin, deleteAdmin, updateAdmin } from "@/services/AdminService";
import {create} from "zustand";

interface AdminState {
    admins: Admin[];
    error: string | null;
    loading: boolean;
    
    getAllAdmin: () => Promise<void>;
    createAdmin: (user: User, admin: Admin) => Promise<void>;
    updateAdmin: (id: string, admin: Admin, user: User) => Promise<void>;
    deleteAdmin: (id: string) => Promise<void>;
}

export const UseAdminStore = create<AdminState>((set) => ({
    admins: [],
    error: null,
    loading: false,
    getAllAdmin: async() => {
      try {
        set({loading: true});
        const data: Admin[] = await getAllAdmin();
        set({admins: data, loading: false})
      } catch (e: any) {
        set({
            loading: false,
            error: e
        })
      }
    },
    createAdmin: async(user: User, admin: Admin) => {
      try {
        const newData: Admin = await createAdmin(user, admin);
        set((state)=>({
            admins: [...state.admins, newData]
        }))
      } catch (e: any) {
        set({error: e});
      }
    },
    updateAdmin: async(id: string, admin: Admin, user: User) => {
        try {
            const updated: Admin = await updateAdmin(id, admin, user);
            set((state) => ({
                admins: state.admins.map((item) => item.id === id ? updated: item)
            }));
        } catch (e: any) {
            set({error: e});
        }
    },
    deleteAdmin: async(id: string) => {
        try {
            await deleteAdmin(id);
            set((state) =>({
                admins: state.admins.filter((item) => item.id !== id)
            }));
        } catch (e: any) {
            set({error: e});
        }
    }
}))