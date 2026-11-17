"use client";
import NavbarSidebar from "@/layout/NavbarSidebar";
import ProtectedRoute from "@/router/ProtectedRoute";
import TableComponent from "@/components/table/TableComponent";
import { Edit, Trash, Search, Plus } from "lucide-react";
import { useAdmin } from "@/hooks/UseAdmin";
import { AdminColumn } from "@/components/table/TableHeaderColumn";
import AddAdminForm from "@/components/form/AddAdminForm";
import { useState } from "react";;
import DeleteAdminDialog from "@/components/dialog/ConfimDeleteAdmin";
import { Admin } from "@/@types/Admin";
import { User } from "@/@types/User";
import EditAdminForm from "@/components/form/EditAdminForm";
export default function ManageUser() {
  const {admins, createAdmin, deleteAdmin, updateAdmin, searchItem, setSearchItem} = useAdmin();
  const [isOpenAddForm, setIsOpenAddform] = useState(false);
  const [isOpenDeleteDialog, setIsOpenDeleteDialog] = useState(false);
  const [deletedId, setDeletedId] = useState("")
  const [deletedName, setDeletedName] = useState("");
  const [isOpenEditForm, setIsOpenEditForm] = useState(false);
  const [dataForEdit, setDataForEdit] = useState<Admin>();
  const [selectedEditId, setSelectedEditId] = useState("");
  async function handleEditForm (admin: Admin, user: User){
    console.log(selectedEditId);
    console.log(admin);
    console.log(user);
    await updateAdmin(selectedEditId, admin, user);
    setIsOpenEditForm(false);
  }
  async function handleSubmitAddForm(admin: Admin, user: User){
     await createAdmin(user, admin);
     setIsOpenAddform(false);
  }
  async function handleDelete() {
    await deleteAdmin(deletedId);
    setIsOpenDeleteDialog(false);
  }
  return (
    <ProtectedRoute>
      <NavbarSidebar>
        <div className="mb-4 flex flex-col gap-3 rounded-lg bg-white p-3 shadow-2xl sm:flex-row sm:items-center sm:justify-between">
          <div className="relative w-full sm:max-w-sm">
            <Search
              size={18}
              className="pointer-events-none absolute left-3 top-1/2 -translate-y-1/2 text-slate-400"
            />
            <input
              type="text" value={searchItem} onChange={(e) => setSearchItem(e.target.value)}
              placeholder="ຄົ້ນຫາ ລະຫັດ, ຊື່, ເບີໂທ, ອີເມວ..."
              className="w-full rounded-lg border border-slate-300 py-2 pl-10 pr-4 text-slate-700 placeholder:text-slate-400 transition focus:border-red-600 focus:outline-none focus:ring-2 focus:ring-red-600/20"
            />
          </div>

          <button onClick={()=>setIsOpenAddform(true)} className="flex cursor-pointer items-center justify-center gap-2 rounded-lg bg-red-600 px-5 py-2 font-medium text-white shadow-md transition duration-200 hover:bg-red-700 hover:shadow-lg active:scale-95">
            <Plus size={18} />
            ເພີ່ມຂໍ້ມູນ
          </button>
        </div>

        <TableComponent columns={AdminColumn} data={admins}>
          {(data, index, globalIndex) => (
            <tr key={index} className="hover:bg-indigo-50/50 transition-colors">
              <td className="py-3 px-4 text-slate-700">{globalIndex + 1}</td>
              <td className="py-3 px-4 text-slate-700 font-bold">{data.id?.toUpperCase()}</td>
              <td className="py-3 px-4 text-slate-700">{data.name} {data.lastname}</td>
              <td className="py-3 px-4 text-slate-700">{data.gender === "MALE"? "ຊາຍ": "ຍິງ"}</td>
              <td className="py-3 px-4 text-slate-700">{data.contact}</td>
              <td className="py-3 px-4 text-slate-700">{data.email}</td>
              <td className="py-3 px-4 text-slate-700">{data.user?.username}</td>
              <td>
                <div className="flex items-center justify-center gap-1.5">
                  <button onClick={()=>{
                    setDataForEdit(data);
                    setSelectedEditId(String(data.id));
                    setIsOpenEditForm(true);
                    }} className="transform cursor-pointer text-indigo-600 transition duration-200 hover:scale-95 hover:text-indigo-800">
                    <Edit />
                  </button>
                  <button onClick={()=>{
                    setDeletedId(String(data.id));
                    setDeletedName(String(data.name));
                    setIsOpenDeleteDialog(true);
                  }} className="transform cursor-pointer text-red-600 transition duration-200 hover:scale-95 hover:text-red-800">
                    <Trash />
                  </button>
                </div>
              </td>
            </tr>
          )}
        </TableComponent>
        <AddAdminForm isOpenForm={isOpenAddForm} onClose={()=>setIsOpenAddform(false)} onSubmit={handleSubmitAddForm}/>
        <DeleteAdminDialog isOpenDeleteDialog={isOpenDeleteDialog} onClose={()=>setIsOpenDeleteDialog(false)} onSubmit={handleDelete} id={deletedId} name={deletedName} />
        <EditAdminForm data={dataForEdit} isOpenEditForm={isOpenEditForm} onClose={() =>setIsOpenEditForm(false)} onSubmit={handleEditForm}/>
      </NavbarSidebar>
    </ProtectedRoute>
  );
}