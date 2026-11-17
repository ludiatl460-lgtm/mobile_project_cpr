"use client";
import NavbarSidebar from "@/layout/NavbarSidebar";
import ProtectedRoute from "@/router/ProtectedRoute";
import TableComponent from "@/components/table/TableComponent";
import { JobColumn } from "@/components/table/TableHeaderColumn";
import { Edit, Trash, Search, Plus } from "lucide-react";
import { UseJob } from "@/hooks/UseJob";
import { useState } from "react";
import AddJobForm from "@/components/form/AddJobForm";
import { Job } from "@/@types/Job";
import EditJobForm from "@/components/form/EditJobForm";
import DeleteJobDialog from "@/components/dialog/DeleteJobDialog";

export default function ManageJob() {
const {jobs, createJob, updateJob, deleteJob, seaarchItem, setSearchItem} = UseJob();
const [openAddForm, setOpenAddForm] = useState(false);
const [openEditForm, setOpenEditForm] = useState(false);
const [openDeletDialog, setOpenDeleteDialog] = useState(false);
const [selectToDelete, setSelectToDelete] = useState<Job>()
const [editData, setEditData] = useState<Job>()

async function handleSubmit(data: Job){
   await createJob(data);
   setOpenAddForm(false);
}

async function handleSubmitEditForm(data:Job) {
  await updateJob(String(editData?.id), data);
  setOpenEditForm(false);
}

async function handleDeleteJob() {
  await deleteJob(String(selectToDelete?.id));
  setOpenDeleteDialog(false);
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
              type="text" value={seaarchItem} onChange={(e)=>setSearchItem(e.target.value)}
              placeholder="ຄົ້ນຫາ ລະຫັດ ແລະ ອາຊີບ"
              className="w-full rounded-lg border border-slate-300 py-2 pl-10 pr-4 text-slate-700 placeholder:text-slate-400 transition focus:border-red-600 focus:outline-none focus:ring-2 focus:ring-red-600/20"
            />
          </div>

          <button onClick={()=>setOpenAddForm(true)} className="flex cursor-pointer items-center justify-center gap-2 rounded-lg bg-red-600 px-5 py-2 font-medium text-white shadow-md transition duration-200 hover:bg-red-700 hover:shadow-lg active:scale-95">
            <Plus size={18} />
            ເພີ່ມຂໍ້ມູນ
          </button>
        </div>

        <TableComponent columns={JobColumn} data={jobs}>
          {(data, index, globalIndex) => (
            <tr key={index} className="hover:bg-indigo-50/50 transition-colors">
              <td className="py-3 px-4 text-slate-700">{globalIndex + 1}</td>
              <td className="py-3 px-4 text-slate-700 font-bold">{data.id?.toUpperCase()}</td>
              <td className="py-3 px-4 text-slate-700">{data.name}</td>
              <td>
                <div className="flex items-center justify-start ml-4 gap-1.5">
                  <button onClick={()=> {
                    setEditData(data);
                    setOpenEditForm(true);
                  }}
                   className="transform cursor-pointer text-indigo-600 transition duration-200 hover:scale-95 hover:text-indigo-800">
                    <Edit />
                  </button>
                  <button onClick={()=> {
                    setSelectToDelete(data);
                    setOpenDeleteDialog(true);
                  }}
                   className="transform cursor-pointer text-red-600 transition duration-200 hover:scale-95 hover:text-red-800">
                    <Trash />
                  </button>
                </div>
              </td>
            </tr>
          )}
        </TableComponent>
        <AddJobForm isOpenAddForm={openAddForm} onClose={()=>setOpenAddForm(false)} onSubmitForm={handleSubmit} />
        <EditJobForm isOpenform={openEditForm} onClose={()=>setOpenEditForm(false)} data={editData} onSubmitForm={handleSubmitEditForm} />
        <DeleteJobDialog isOpen={openDeletDialog} onClose={()=>setOpenDeleteDialog(false)} onDelete={handleDeleteJob} name={selectToDelete?.name || ""} />
      </NavbarSidebar>
    </ProtectedRoute>
  );
}