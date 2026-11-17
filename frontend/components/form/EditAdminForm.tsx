import { Admin } from "@/@types/Admin";
import { User } from "@/@types/User";
import { Save, X } from "lucide-react";
import { FormEvent, useState } from "react";
interface Props {
   isOpenEditForm: boolean,
   data?: Admin | null,
   onClose: ()=> void;
   onSubmit: (editAdminData: Admin, editUserData: User) => Promise<void>;
}

export default function EditAdminForm({data, isOpenEditForm, onClose, onSubmit}:Props){
   if(isOpenEditForm === false){
     return null;
   }
   const [adminFormData, setAdminFormData] = useState<Admin>({
         name: data?.name || "",
         lastname: data?.lastname || "",
         gender: data?.gender || "MALE",
         contact: data?.contact || "",
         email: data?.email || ""
   });
   const [userFormData, setUserFormData] = useState<User>({
         username: data?.user?.username || "",
         password: "",
         role: "ADMIN"
   })
   const onHandleSubmitForm = (e: FormEvent) => {
       e.preventDefault()
       onSubmit(adminFormData, userFormData);
   }
   return (
      <div className="fixed inset-0 z-50 h-screen w-full bg-black/40 backdrop-blur-sm flex justify-center items-center">
         <div className="max-w-2xl w-full rounded-xl bg-white max-h-[90vh] flex flex-col overflow-hidden">
            <div className="h-[60px] px-5 flex justify-between items-center bg-indigo-950 rounded-t-xl flex-none">
               <h1 className="text-white font-bold text-lg">ຟອມແກ້ໄຂແອັດມິນ</h1>
               <button onClick={onClose} className="bg-red-600 rounded-lg p-2 hover:scale-95 hover:bg-red-700 cursor-pointer text-white transition-all"><X/></button>
            </div>
            <form onSubmit={onHandleSubmitForm} className="p-5 flex-1 overflow-y-auto">
              <h1 className="mb-3 font-bold text-xl text-slate-800">ຂໍ້ມູນສ່ວນຕົວ</h1>
              <div className="flex flex-col md:flex-row justify-between gap-3 mb-3">
                  <div className="w-full">
                     <label htmlFor="">ຊື່</label>
                     <input type="text" required placeholder="Admin"
                      value={adminFormData.name} onChange={(e)=>setAdminFormData({...adminFormData,  name: e.target.value})}
                      className="outline-none border px-3 py-2 rounded-lg w-full border-gray-400/55 focus:ring-2 focus:ring-red-300" />
                  </div>
                  <div className="w-full">
                     <label htmlFor="">ນາມສະກຸນ</label>
                     <input type="text" required placeholder="Phonepheng"
                      value={adminFormData.lastname} onChange={(e)=> setAdminFormData({...adminFormData, lastname: e.target.value})}
                      className="outline-none border px-3 py-2 rounded-lg w-full border-gray-400/55 focus:ring-2 focus:ring-red-300" />
                  </div>
              </div>
              <div className="flex flex-col md:flex-row justify-between gap-3 mb-3">
                  <div className="w-full">
                    <label htmlFor="">ເພດ</label>
                    <select value={adminFormData.gender} onChange={(e)=>setAdminFormData({...adminFormData, gender: e.target.value})} className="outline-none border px-3 py-1.5 rounded-lg w-full border-gray-400/55 focus:ring-2 focus:ring-red-300">
                       <option value="MALE">ຊາຍ</option>
                       <option value="FEMALE">ຍິງ</option>
                    </select>
                  </div>
                   <div className="w-full">
                     <label htmlFor="">ເບີໂທລະສັບ</label>
                     <input type="tel" required placeholder="020xxxxxxxx"
                     value={adminFormData.contact} onChange={(e)=>setAdminFormData({...adminFormData, contact: e.target.value})}
                      className="outline-none border px-3 py-2 rounded-lg w-full border-gray-400/55 focus:ring-2 focus:ring-red-300" />
                  </div>
              </div>
              <div className="flex flex-col md:flex-row justify-between gap-3 mb-5">
                  <div className="w-full">
                     <label htmlFor="">ອີເມວ</label>
                     <input type="email" required placeholder="example@gmail.com"
                      value={adminFormData.email} onChange={(e) => setAdminFormData({...adminFormData, email: e.target.value})}
                      className="outline-none border px-3 py-2 rounded-lg w-full border-gray-400/55 focus:ring-2 focus:ring-red-300" />
                  </div>
              </div>
              <h1 className="mb-3 font-bold text-xl text-slate-800">ຂໍ້ມູນການເຂົ້າສູ່ລະບົບ</h1>
               <div className="flex flex-col md:flex-row justify-between gap-3 mb-5">
                  <div className="w-full">
                     <label htmlFor="">ຊື່ຜູ້ໃຊ້ລະບົບ</label>
                     <input type="text" required placeholder="username"
                     value={userFormData.username} onChange={(e) => setUserFormData({...userFormData, username: e.target.value})}
                      className="outline-none border px-3 py-2 rounded-lg w-full border-gray-400/55 focus:ring-2 focus:ring-red-300" />
                  </div>
                  <div className="w-full">
                     <label htmlFor="">ລະຫັດຜ່ານ ( ຖ້າບໍ່ຕ້ອງການປ່ຽນໃຫ້ປ່ອຍຫວ່າງ )</label>
                     <input type="text" placeholder="P@ssword#2026" value={userFormData.password}
                      onChange={(e) => setUserFormData({...userFormData, password: e.target.value})}
                      className="outline-none border px-3 py-2 rounded-lg w-full border-gray-400/55 focus:ring-2 focus:ring-red-300" />
                  </div>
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
   )
}