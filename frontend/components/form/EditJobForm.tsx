import { Job } from "@/@types/Job";
import { Save, X } from "lucide-react";
import { useState, FocusEvent, FormEvent } from "react";
interface Props {
   isOpenform: boolean;
   data?: Job;
   onClose: () => void;
   onSubmitForm: (data: Job) => Promise<void>;
}

export default function EditJobForm({isOpenform, onClose, onSubmitForm, data}: Props){
   if(isOpenform === false) return null;
   const [formData, setFormData] = useState<Job>({
         name: data?.name || ""
   });
   const handleSubmitForm = (e: FormEvent) => {
         e.preventDefault();
         onSubmitForm(formData);
   }
   return (
     <div className="fixed flex h-screen items-center justify-center inset-0 z-50 bg-black/40 backdrop-blur-sm">
         <div className="w-full max-w-md max-h-[90vh] bg-white rounded-xl flex flex-col overflow-hidden">
            <div className="w-full h-[60px] flex flex-none items-center justify-between px-5 bg-indigo-950 rounded-t-xl">
                  <h1 className="text-white font-bold text-lg">ຟອມແກ້ໄຂຂໍ້ມູນ</h1>
                  <button onClick={onClose} className="p-2 rounded-lg cursor-pointer bg-red-600 text-white hover:bg-red-800"><X/></button>
            </div>
            <div className="w-full flex-1 p-5 overflow-y-auto">
               <form action="" onSubmit={handleSubmitForm}>
                  <div className="mb-5">
                    <label htmlFor="">ອາຊີບ</label>
                    <input type="text" required placeholder="ກະລຸນາປ້ອນອາຊີບ" value={formData.name} onChange={(e)=> setFormData({...formData,name: e.target.value})}
                    className="outline-none border px-3 py-2 rounded-lg w-full border-gray-400/55 focus:ring-2 focus:ring-red-300"
                    />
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