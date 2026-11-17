import {create} from "zustand";
import { Mechanic } from "@/@types/Mechanic";
import { ApprovMechanic, getAllMechanic, RejectMechanic } from "@/services/MechanicService";

interface MechanicState {
    mechanics_pending: Mechanic[];
    loading: boolean;
    error: string | null;
    mechanics_approved: Mechanic[];
    mechanics_returned: Mechanic[];
    mechanics_rejected: Mechanic[];
    getAllMechanic: () => Promise<void>;
    ApproveMechanic: (id: string) => Promise<void>;
    RejectMechanic: (id:string, remark: string) => Promise<void>;
}

export const UseMechanicStore = create<MechanicState>((set)=>({
    mechanics_pending: [],
    mechanics_approved: [],
    mechanics_returned: [],
    mechanics_rejected: [],
    loading: false,
    error: null,
    getAllMechanic: async() => {
       try {
         set({loading: true});
         const data: Mechanic[] = await getAllMechanic();
         set({
           loading: false,
           mechanics_pending: data.filter((item) => item.status === "PENDING"),
           mechanics_approved: data.filter((item) => item.status === "APPROVED"),
           mechanics_returned: data.filter((item) => item.status === "RETURNED"),
           mechanics_rejected: data.filter((item) => item.status === "REJECTED")
         })
       } catch (error: any) {
         set({
           loading: false,
           error: error
         })
       }
    },
    ApproveMechanic: async(id: string) => {
         try {
            set({loading: true});
            const newData: Mechanic = await ApprovMechanic(id);
            set((state)=>({
              loading: false,
              mechanics_pending: state.mechanics_pending.filter((item) => item.id !== id),
              mechanics_approved: [...state.mechanics_approved, newData]
            }))
         } catch (error: any) {
              set({error: error, loading: false})    
         }
    },
    RejectMechanic: async(id: string, remark: string) => {
      try {
        set({loading: true});
        const result = await RejectMechanic(id, remark);
        set((state)=> ({
          loading: false,
          mechanics_pending: state.mechanics_pending.filter((item) => item.id !== id),
          mechanics_rejected: [...state.mechanics_rejected, result]
        }))
      } catch (e: any) {
        set({loading: false, error: e});
      }
    }
}))