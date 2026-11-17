"use client";
import NavbarSidebar from "@/layout/NavbarSidebar";
import ProtectedRoute from "@/router/ProtectedRoute";
import TableComponent from "@/components/table/TableComponent";
import { ResultColumn } from "@/components/table/TableHeaderColumn";
import { Edit, Trash, Search, Plus } from "lucide-react";

export default function Dashboard() {
  const data = [
    {
      id: "R001",
      createdAt: "2026-11-01T09:30:00.000Z",
      name: "ສົມຈິດ ວົງສະຫວັນ",
      gender: "MALE",
      contact: "020 5555 1234",
      email: "somchit@example.com",
    },
    {
      id: "R002",
      createdAt: "2026-11-02T14:15:00.000Z",
      name: "ນາງ ບົວຄຳ ແກ້ວມະນີ",
      gender: "FEMALE",
      contact: "020 7777 5678",
      email: "bouakham@example.com",
    },
    {
      id: "R003",
      createdAt: "2026-11-03T08:00:00.000Z",
      name: "ທ້າວ ຄຳຜຸຍ ສີສະຫວັດ",
      gender: "MALE",
      contact: "030 9999 4321",
      email: "khamphouy@example.com",
    },
  ];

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
              type="text"
              placeholder="ຄົ້ນຫາ ລະຫັດ, ຊື່, ເບີໂທ, ອີເມວ..."
              className="w-full rounded-lg border border-slate-300 py-2 pl-10 pr-4 text-slate-700 placeholder:text-slate-400 transition focus:border-red-600 focus:outline-none focus:ring-2 focus:ring-red-600/20"
            />
          </div>

          <button className="flex cursor-pointer items-center justify-center gap-2 rounded-lg bg-red-600 px-5 py-2 font-medium text-white shadow-md transition duration-200 hover:bg-red-700 hover:shadow-lg active:scale-95">
            <Plus size={18} />
            ເພີ່ມຂໍ້ມູນ
          </button>
        </div>

        <TableComponent columns={ResultColumn} data={data}>
          {(data, index, globalIndex) => (
            <tr key={index} className="hover:bg-indigo-50/50 transition-colors">
              <td className="py-3 px-4 text-slate-700">{globalIndex + 1}</td>
              <td className="py-3 px-4 text-slate-700">{data.id}</td>
              <td className="py-3 px-4 text-slate-700">{data.createdAt}</td>
              <td className="py-3 px-4 text-slate-700">{data.name}</td>
              <td className="py-3 px-4 text-slate-700">{data.gender}</td>
              <td className="py-3 px-4 text-slate-700">{data.contact}</td>
              <td className="py-3 px-4 text-slate-700">{data.email}</td>
              <td>
                <div className="flex items-center justify-center gap-1.5">
                  <button className="transform cursor-pointer text-indigo-600 transition duration-200 hover:scale-95 hover:text-indigo-800">
                    <Edit />
                  </button>
                  <button className="transform cursor-pointer text-red-600 transition duration-200 hover:scale-95 hover:text-red-800">
                    <Trash />
                  </button>
                </div>
              </td>
            </tr>
          )}
        </TableComponent>
      </NavbarSidebar>
    </ProtectedRoute>
  );
}