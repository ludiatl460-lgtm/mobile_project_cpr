import { Job } from "@/@types/Job";
import api from "@/config/axios";
import { toast } from "react-toastify";

export const getAllJob = async()=> {
  try {
      return (await api.get("/job")).data;
  } catch (e: any) {
         console.error(e);
         throw e;
  }
}

export const createJob = async(job: Job) => {
  try {
    const res = await api.post("/job", job);
    toast.success("ເພີ່ມອາຊີບສຳເລັດ");
    return res.data;
  } catch (e: any) {
    toast.error(e || "ເພີ່ມອາຊີບລົ້ມເຫຼວ");
    console.error(e);
    throw e;
  }
}

export const updateJob = async(id: string, job: Job) => {
  try {
    const res = await api.patch(`/job/${id}`, job);
    toast.success("ແກ້ໄຂອາຊີບສຳເລັດ");
    return res.data;
  } catch (e: any) {
    toast.error(e || "ແກ້ໄຂອາຊີບບໍ່ສຳເລັດ");
    console.error(e);
    throw e;
  }
}

export const deletJob = async (id: string) => {
  try {
    const res = await api.delete(`/job/${id}`);
    toast.success("ລົບອາຊີບສຳເລັດ");
    return res.data;
  } catch (e: any) {
    toast.error("ລົບອາຊີບບໍ່ສຳເລັດ");
    console.error(e);
    throw e;
  }
}