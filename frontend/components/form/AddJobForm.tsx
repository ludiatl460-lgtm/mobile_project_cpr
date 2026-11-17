import { Job } from "@/@types/Job";
import { Save, X } from "lucide-react";
import { FormEvent, useState } from "react";

interface Props {
   isOpenAddForm: boolean;
   onClose: () => void;
   onSubmitForm: (data: Job) => Promise<void>;
}

export default function AddJobForm({isOpenAddForm,onClose, onSubmitForm}: Props) {
  if(isOpenAddForm === false){
    return null;
  }
  const [formData, setFormData] = useState<Job>({
         name: ""
  })
  const handleSubmit = (e: FormEvent) => {
         e.preventDefault()
         onSubmitForm(formData);
  }
   return (
     <div className="h-screen w-full items-center justify-center flex bg-black/40 backdrop-blur-sm fixed inset-0 z-50">
         <div className="flex flex-col w-full max-w-md overflow-hidden max-h-[90vh] bg-white rounded-xl">
            <div className="flex px-5 flex-none h-[60px] justify-between items-center bg-indigo-950">
              <h1 className="font-bold text-lg text-white">ຟອມເພີ່ມອາຊີບ</h1>
              <button onClick={onClose} className="rounded-lg p-2 bg-red-600 cursor-pointer text-white hover:bg-red-700 scale-95"><X/></button>
            </div>
            <div className="p-5 flex flex-1 overflow-y-auto w-full">
              <form action="" onSubmit={handleSubmit} className="w-full">
                  <div className="mb-5">
                     <label htmlFor="">ອາຊີບ</label>
                     <input type="text" value={formData.name} onChange={(e)=>setFormData({...formData, name: e.target.value})} placeholder="ກະລຸນາປ້ອນອາຊີບ" required className="outline-none border px-3 py-2 rounded-lg w-full border-gray-400/55 focus:ring-2 focus:ring-red-300" />
                  </div>
                   <div className="flex justify-end">
                     <button
                        type="submit"
                        className="px-4 py-2 rounded-lg bg-indigo-900 hover:bg-indigo-950 cursor-pointer hover:scale-95 text-white transition-all shadow-md active:scale-95"
                         >
                        <div className="flex items-center gap-1.5">
                          <Save size={18} />
                          <span>ບັນທຶກ</span>
                        </div>
                     </button>
                   </div>
              </form>
            </div>
         </div>
     </div>
   )
}