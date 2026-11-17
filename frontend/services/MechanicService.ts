import api from "@/config/axios";
import { toast } from "react-toastify";

export const ApprovMechanic = async(id: string) => {
  try {
    const res = await api.patch(`/mechanic/${id}`, {status :"APPROVED"});
    toast.success("ອະນຸມັດຊ່າງສຳເລັດ");
    return res.data;
  } catch (error: any) {
    toast.error(error || "ອະນຸມັດລົ້ມເຫຼວ");
    console.error(error);
    throw error;
  }
}

export const RejectMechanic = async(id: string, remark: string) => {
  try {
    const res = await api.patch(`/mechanic/${id}`, {status: "REJECTED", rejectedRemark: remark});
    toast.success("ປະຕິເສດສຳເລັດ");
    return res.data;
  } catch (e: any) {
    console.error(e);
    toast.error(e || "ການປະຕິເສດລົ້ມເຫຼວ");
    throw e;
  }
}

export const getAllMechanic = async () => {
   try {
    const res = await api.get(`/mechanic`);
    return res.data;
  } catch (error: any) {
    toast.error(error || "ໂຫລດຂໍ້ມູນຊ່າງລົ້ມເຫຼວ");
    console.error(error);
    throw error;
  }      
}

export const kycMechanic = async(kycID: string, username: string, password: string) => {
   try {
     const user = await api.post("/user", {username: username, password: password, role: "MECHANIC"});
     const kycMechanic = await api.patch(`/mechanic/${kycID}`, {userId: user.data.id});
     toast.success("ການຢືນຢັນຕົວຕົນສຳເລັດ");
     return kycMechanic;
   } catch (e: any) {
    if(e.response && e.response.status === 400){
       toast.error("ຊື່ຜູ້ໃຊ້ນີ້ມີໃນລະບົບແລ້ວ")
    }
    else{
      toast.error(e || "Server error");
    }
    throw e;
   }
}