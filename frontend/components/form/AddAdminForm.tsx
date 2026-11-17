import { Admin } from "@/@types/Admin";
import { User } from "@/@types/User";
import { X, Save } from "lucide-react";
import { FormEvent, useState } from "react";

interface Props {
  isOpenForm: boolean;
  onClose: () => void;
  onSubmit: (admin: Admin, user: User) => void | Promise<void>;
}

export default function AddAdminForm({ isOpenForm, onClose, onSubmit }: Props) {
  const [formUserData, setFormUserData] = useState<User>({
    username: "",
    password: "",
    role: "ADMIN",
  })
  const [formData, setFormData] = useState<Admin>({
    name: "",
    lastname: "",
    gender: "MALE",
    contact: "",
    email: "",
    userId: ""
  })
  if (isOpenForm === false) return null;

  const handleSubmit = (e: FormEvent) => {
    e.preventDefault();
    onSubmit(formData, formUserData);
  };

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/60 backdrop-blur-sm p-4">
      <div className="w-full max-w-2xl max-h-[90vh] flex flex-col rounded-xl bg-white shadow-2xl overflow-hidden">
        <div className="w-full bg-indigo-950 flex-none">
          <div className="flex h-[60px] px-5 justify-between items-center">
            <p className="text-lg font-bold text-white">ຟອມເພີ່ມແອັດມິນ</p>
            <button
              type="button"
              onClick={onClose}
              className="bg-red-600 rounded-lg p-2 hover:scale-95 hover:bg-red-700 cursor-pointer text-white transition-all"
            >
              <X size={20} />
            </button>
          </div>
        </div>
        <form onSubmit={handleSubmit} className="flex-1 overflow-y-auto px-5 py-6">
          <h1 className="mb-3 font-bold text-xl text-slate-800">ຂໍ້ມູນສ່ວນຕົວ</h1>
          
          <div className="flex flex-col md:flex-row gap-3 mb-3">
            <div className="w-full">
              <label className="block text-sm font-medium text-slate-700 mb-1">ຊື່</label>
              <input
                type="text"
                required value={formData.name} onChange={(e)=>setFormData({...formData, name: e.target.value})}
                placeholder="ພອນປະສິດ"
                className="outline-none border px-3 py-2 rounded-lg w-full border-gray-400/55 focus:ring-2 focus:ring-red-300"
              />
            </div>
            <div className="w-full">
              <label className="block text-sm font-medium text-slate-700 mb-1">ນາມສະກຸນ</label>
              <input
                type="text" value={formData.lastname} onChange={(e) => setFormData({...formData, lastname: e.target.value})}
                placeholder="ແກ້ວມີໄຊ"
                className="outline-none border px-3 py-2 rounded-lg w-full border-gray-400/55 focus:ring-2 focus:ring-red-300"
              />
            </div>
          </div>

          <div className="flex flex-col md:flex-row gap-3 mb-3">
            <div className="w-full">
              <label className="block text-sm font-medium text-slate-700 mb-1">ເພດ</label>
              <select value={formData.gender} onChange={(e) => setFormData({...formData, gender: e.target.value})}
                className="outline-none border px-3 py-2 rounded-lg w-full border-gray-400/55 focus:ring-2 focus:ring-red-300 bg-white"
              >
                <option value="MALE">ຊາຍ</option>
                <option value="FEMALE">ຍິງ</option>
              </select>
            </div>
            <div className="w-full">
              <label className="block text-sm font-medium text-slate-700 mb-1">ເບີໂທລະສັບ</label>
              <input
                type="tel"
                maxLength={11}
                required value={formData.contact} onChange={(e) => setFormData({...formData, contact: e.target.value})}
                placeholder="020xxxxxxxx"
                className="outline-none border px-3 py-2 rounded-lg w-full border-gray-400/55 focus:ring-2 focus:ring-red-300"
              />
            </div>
          </div>

          <div className="flex flex-col md:flex-row gap-3 mb-5">
            <div className="w-full">
              <label className="block text-sm font-medium text-slate-700 mb-1">ອີເມວ</label>
              <input value={formData.email} onChange={(e) => setFormData({...formData, email: e.target.value})}
                type="email" required
                placeholder="example@gmail.com"
                className="outline-none border px-3 py-2 rounded-lg w-full border-gray-400/55 focus:ring-2 focus:ring-red-300"
              />
            </div>
          </div>

          <h1 className="mb-3 font-bold text-xl text-slate-800">ຂໍ້ມູນການເຂົ້າສູ່ລະບົບ</h1>
          
          <div className="flex flex-col md:flex-row gap-3 mb-5">
            <div className="w-full">
              <label className="block text-sm font-medium text-slate-700 mb-1">ຊື່ຜູ້ໃຊ້ລະບົບ</label>
              <input
                type="text" value={formUserData.username} onChange={(e) => setFormUserData({...formUserData, username: e.target.value})}
                placeholder="Admin00001"
                className="outline-none border px-3 py-2 rounded-lg w-full border-gray-400/55 focus:ring-2 focus:ring-red-300"
              />
            </div>
            <div className="w-full">
              <label className="block text-sm font-medium text-slate-700 mb-1">ລະຫັດຜ່ານ</label>
              <input
                required value={formUserData.password} onChange={(e)=>setFormUserData({...formUserData, password: e.target.value})}
                type="text"
                placeholder="P@ssword#2026"
                className="outline-none border px-3 py-2 rounded-lg w-full border-gray-400/55 focus:ring-2 focus:ring-red-300"
              />
            </div>
          </div>
          <div className="flex justify-end items-center pt-2 border-t border-slate-100">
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
  );
}