import api from "api/axios";

export const getMechanicById = async(id: string) => {
   try {
         const res = await api.get(`/mechanic/${id}`);
         return res.data;
   } catch (error: any) {
         console.error(error);
         throw error;
   }
}