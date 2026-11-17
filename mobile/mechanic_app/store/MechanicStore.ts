import {create} from "zustand";
import { getMechanicById } from "services/MechanicService";
import { Mechanic } from "types/Mechanic";

interface MechanicState {
   mechanic: Mechanic | null;
   error: string | null;
   loading: boolean;
   getMechanicById: (id: string) => Promise<void>;
}

export const useMechanicStore = create<MechanicState>((set)=>({
         mechanic: null,
         error: null,
         loading: false,
         getMechanicById: async(id: string) => {
           try {
             set({loading: true});
             const data: Mechanic = await getMechanicById(id);
             set({loading: false, mechanic: data});  
           } catch (e: any) {
                set({error: e, loading: false})  
           }
         }
}))