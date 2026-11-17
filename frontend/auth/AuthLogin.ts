import api from "@/config/axios";
import { toast } from "react-toastify";
export const AuthLogin = async(username: string, password: string) => {
   try {
     const res = await api.post("/auth/login", {username, password});
     localStorage.setItem("token", res.data.access_token);
     localStorage.setItem("userId", res.data.user.id);
     localStorage.setItem("role", res.data.user.role);
     toast.success("ເຂົ້າສູ່ລະບົບສຳເລັດ");
     return res.data;
   } catch (e: any) {
     if (e.response && e.response.status === 401) {
      toast.error("ຊື່ຜູ້ໃຊ້ ຫຼື ລະຫັດຜ່ານບໍ່ຖືກຕ້ອງ");
    } else {
      toast.error("ເກີດຂໍ້ຜິດພາດໃນເຊີບເວີ");
    }  
    throw e;
   }
}