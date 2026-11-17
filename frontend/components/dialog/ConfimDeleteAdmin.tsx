interface Prorps {
   isOpenDeleteDialog: boolean;
   onSubmit: () => Promise<void>
   onClose: () => void;
   id: string;
   name: string;
}

export default function DeleteAdminDialog({isOpenDeleteDialog, onClose, onSubmit, id, name}: Prorps) {
   if(isOpenDeleteDialog === false) return null;
   return (
     <div className="fixed inset-0 z-50 h-screen w-full bg-black/40 backdrop-blur-sm flex items-center justify-center px-2">
         <div className="max-w-xl flex flex-col rounded-xl bg-white">
            <div className="w-full flex items-center h-[60px] px-5 rounded-t-xl bg-indigo-950">
               <h1 className="text-base md:text-lg text-white">ຢືນຢັນການລົບ</h1>
            </div>   
            <div className="p-5">
                <h1 className="text-base md:text-lg text-indigo-950">ID: <span className="font-bold">{id.toUpperCase()}</span></h1>
               <p>ຕ້ອງການລົບແອັດມິນ: <span className="font-bold">{name}</span> ແທ້ ຫຼື ບໍ?</p>
            </div>
            <div className="flex justify-end p-5">
               <div className="flex gap-2">
                  <button onClick={onClose} className="rounded-lg px-3 py-2 bg-gray-100 border border-gray-400/40 cursor-pointer hover:bg-gray-200">ຍົກເລີກ</button>
                  <button onClick={onSubmit} className="rounded-lg px-3 py-2 bg-red-600 cursor-pointer hover:bg-red-700 text-white">ຕົກລົງ</button>
               </div>
            </div>
         </div>
     </div>
   )
}