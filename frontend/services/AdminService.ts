import api from "@/config/axios";
import { Admin } from "@/@types/Admin";
import { User } from "@/@types/User";
import { toast } from "react-toastify";

export const createAdmin = async (user: User, admin: Admin) => {
   const payload = {
      username: String(user?.username ?? "").trim(),
      password: String(user?.password ?? "").trim(),
      role: "ADMIN" as const,
   };

   if (!payload.username || !payload.password) {
      const error = new Error("Username and password are required");
      toast.error(error.message);
      throw error;
   }

   if (payload.password.length < 6) {
      const error = new Error("Password must be at least 6 characters");
      toast.error(error.message);
      throw error;
   }

   try {
      const insertUser = await api.post("/user", payload);
      const insertAdmin = await api.post("/admin", { ...admin, userId: insertUser.data.id });
      toast.success("ເພີ່ມແອັດມິນສຳເລັດ");
      return insertAdmin.data;
   } catch (e: any) {
      const message =
         e?.response?.data?.message ||
         e?.response?.data?.error ||
         e?.message ||
         "ການເພີ່ມແອັດມິນບໍ່ສຳເລັດ";

      console.error("Create admin error:", e?.response?.data ?? e);
      toast.error(message);
      throw e;
   }
}

export const getAllAdmin = async() => {
   try {
     const res = await api.get("/admin");
     return res.data;
   } catch (e: any) {
       console.error(e);
       toast.error(e || "ໂຫລດແອັດມິນບໍ່ສຳເລັດ");
       throw e;  
   }
}

export const updateAdmin =async (id: string, admin: Admin, user: User) => {
  try {
       const res = await api.patch(`/admin/${id}`, admin);

       const safeUser = {
         ...user,
         username: String(user?.username ?? "").trim(),
         role: "ADMIN" as const,
       };

       if (safeUser.username) {
         const userPayload: Partial<User> = { username: safeUser.username, role: safeUser.role };

         if (String(user?.password ?? "").trim()) {
           userPayload.password = String(user.password).trim();
         }

         await api.patch(`/user/${res.data.userId}`, userPayload);
       }

       toast.success("ແກ້ໄຂແອັດມິນສຳເລັດ");
       return res.data;
  } catch (e: any) {
        console.error(e);
        toast.error(e || "ແກ້ໄຂແອັດມິນບໍ່ສຳເລັດ");
        throw e; 
  }
}

export const deleteAdmin = async(id: string) => {
  try {
         const res = await api.delete(`/admin/${id}`);
         toast.success("ລົບແອັດມິນສຳເລັດ");
         return res.data;
  } catch (e: any) {
         console.error(e);
         toast.error(e || 'ລົບແອັດມິນບໍ່ສຳເລັດ')
         throw e;
  }
}