interface Props {
   name: string;
   isOpen: boolean;
   onClose: () => void;
   onDelete: () => Promise<void>
}

export default function DeleteJobDialog({isOpen, name, onClose, onDelete}: Props){
   if(isOpen === false) return null;
   return (
     <div className="h-screen w-full items-center justify-center inset-0 z-50 fixed flex backdrop-blur-xs bg-black/40">
         <div className="w-full max-w-sm max-h-[90vh] flex flex-col overflow-hidden bg-white rounded-xl">
            <div className="w-full h-[60px] px-5 bg-indigo-950 flex items-center flex-none rounded-t-xl">
              <h1 className="text-white font-bold text-lg">ຢືນຢັນການລົບອາຊີບ</h1>
            </div>
            <div className="p-5 flex flex-1 overflow-y-auto">
               <div className="w-full">
                  <p className="text-base text-indigo-950 mb-5">
                     ຕ້ອງການລົບອາຊີບ <span className="font-bold">{name}</span> ແທ້ ຫຼື ບໍ?
                  </p>
                 <div className="flex justify-end">
                  <div className="flex gap-2">
                     <button onClick={onClose} className="rounded-lg px-3 py-2 bg-gray-100 border border-gray-400/40 cursor-pointer hover:bg-gray-200">ຍົກເລີກ</button>
                     <button onClick={onDelete} className="rounded-lg px-3 py-2 bg-red-600 cursor-pointer hover:bg-red-700 text-white">ຕົກລົງ</button>
                  </div>
                 </div>
               </div>
            </div>
         </div>
     </div>
   )
}