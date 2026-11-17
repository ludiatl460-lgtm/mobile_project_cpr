"use client";
import NavbarSidebar from "@/layout/NavbarSidebar";
import ProtectedRoute from "@/router/ProtectedRoute";
import TableComponent from "@/components/table/TableComponent";
import { MechanicColumn } from "@/components/table/TableHeaderColumn";
import { Search, X } from "lucide-react";
import { UseMechanic } from "@/hooks/UseMechanic";
import { formatDateTime } from "@/utils/formating";
import { useMemo, useState } from "react";
import { Mechanic } from "@/@types/Mechanic";
import MechanicDetailModal from "@/components/form/ApproveForm";
import { buildWhatsAppLink, buildWhatsAppRejectLink } from "@/utils/whatsapp";
const normalize = (v?: string | null) => (v ?? "").toString().toLowerCase().trim();
const onlyDigits = (v?: string | null) => (v ?? "").replace(/\D/g, "");
const matchKeyword = (m: Mechanic, keyword: string) => {
  const q = normalize(keyword);
  if (!q) return true;

  const laoFull = normalize(`${m.laoName ?? ""} ${m.laoLastName ?? ""}`);
  const engFull = normalize(`${m.engName ?? ""} ${m.engLastName ?? ""}`);
  const genderLao = m.gender === "MALE" ? "ຊາຍ" : m.gender === "FEMALE" ? "ຍິງ" : "";
  const genderEn = normalize(m.gender);
  if (q === genderLao || q === genderEn) return true;

  if (normalize(m.id).includes(q)) return true;
  if (laoFull.includes(q) || engFull.includes(q)) return true;
  const qDigits = onlyDigits(q);
  if (qDigits) {
    const telDigits = onlyDigits(m.tel);
    const telIntl = telDigits.startsWith("0") ? `856${telDigits.slice(1)}` : telDigits;
    if (telDigits.includes(qDigits) || telIntl.includes(qDigits)) return true;
  }
  return false;
};

const matchDateRange = (m: Mechanic, from: string, to: string) => {
  if (!from && !to) return true;
  const created = new Date(m.createdAt);
  if (isNaN(created.getTime())) return false;
  if (from && created < new Date(`${from}T00:00:00`)) return false;
  if (to && created > new Date(`${to}T23:59:59.999`)) return false;
  return true;
};

export default function Dashboard() {
  const { loading, error, mechanic_pending, mechanic_approved, mechanic_rejected, ApproveMechanic, RejectMechanic } = UseMechanic();
  const [selected, setSelected] = useState<Mechanic | null>(null);
  const [selectedStatus, setSelectedStatus] = useState("PENDING");
  const [keyword, setKeyword] = useState("");
  const [dateFrom, setDateFrom] = useState("");
  const [dateTo, setDateTo] = useState("");

  const filteredData = useMemo(() => {
    const source: Mechanic[] =
      (selectedStatus === "PENDING"
        ? mechanic_pending
        : selectedStatus === "APPROVED"
        ? mechanic_approved
        : mechanic_rejected) ?? [];
    return source.filter((m) => matchKeyword(m, keyword) && matchDateRange(m, dateFrom, dateTo));
  }, [selectedStatus, mechanic_pending, mechanic_approved, mechanic_rejected, keyword, dateFrom, dateTo]);

  const hasFilter = !!keyword || !!dateFrom || !!dateTo;
  const clearFilter = () => {
    setKeyword("");
    setDateFrom("");
    setDateTo("");
  };

  const inputCls =
    "w-full rounded-lg border border-slate-300 py-2 pl-3 text-slate-700 placeholder:text-slate-400 transition focus:border-red-600 focus:outline-none focus:ring-2 focus:ring-red-600/20";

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
              value={keyword}
              onChange={(e) => setKeyword(e.target.value)}
              placeholder="ຄົ້ນຫາ ລະຫັດ, ຊື່, ເພດ, ເບີໂທ..."
              className="w-full rounded-lg border border-slate-300 py-2 pl-10 pr-4 text-slate-700 placeholder:text-slate-400 transition focus:border-red-600 focus:outline-none focus:ring-2 focus:ring-red-600/20"
            />
          </div>

          <div className="flex items-center gap-2">
            <input
              type="date"
              value={dateFrom}
              max={dateTo || undefined}
              onChange={(e) => setDateFrom(e.target.value)}
              className={inputCls}
            />
            <p>ຫາ</p>
            <input
              type="date"
              value={dateTo}
              min={dateFrom || undefined}
              onChange={(e) => setDateTo(e.target.value)}
              className={inputCls}
            />
            {hasFilter && (
              <button
                type="button"
                onClick={clearFilter}
                title="ລ້າງການຄົ້ນຫາ"
                className="shrink-0 rounded-lg border border-slate-300 p-2 text-slate-500 transition hover:bg-slate-100 hover:text-red-600"
              >
                <X size={18} />
              </button>
            )}
          </div>

          <div className="">
            <div className="mb-1.5">
              <label htmlFor="status">ສະຖານະການອະນຸມັດ</label>
            </div>
            <select
              id="status"
              value={selectedStatus}
              onChange={(e) => setSelectedStatus(e.target.value)}
              className="w-full rounded-lg border border-slate-300 py-2 pl-4 pr-4 text-slate-700 placeholder:text-slate-400 transition focus:border-red-600 focus:outline-none focus:ring-2 focus:ring-red-600/20"
            >
              <option value="PENDING">PENDING</option>
              <option value="APPROVED">APPROVED</option>
              <option value="REJECTED">REJECTED</option>
            </select>
          </div>
        </div>
        <TableComponent
          key={`${selectedStatus}-${keyword}-${dateFrom}-${dateTo}`}
          columns={MechanicColumn}
          data={filteredData}
        >
          {(data, index, globalIndex) =>
            loading === true ? (
              <tr key={index}>
                <td
                  colSpan={MechanicColumn.length + 1}
                  className="py-8 text-center text-slate-400"
                >
                  ບໍ່ມີຂໍ້ມູນ
                </td>
              </tr>
            ) : (
              <tr key={index} className="hover:bg-indigo-50/50 transition-colors">
                <td className="py-3 px-4 text-slate-700">{globalIndex + 1}</td>
                <td className="py-3 px-4 text-slate-700 font-bold">{data.id?.toUpperCase()}</td>
                <td className="py-3 px-4 text-slate-700">{formatDateTime(data.createdAt)}</td>
                <td className="py-3 px-4 text-slate-700">{data.laoName} {data.laoLastName}</td>
                <td className="py-3 px-4 text-slate-700">{data.engName} {data.engLastName}</td>
                <td className="py-3 px-4 text-slate-700">{data.gender === "MALE" ? "ຊາຍ" : "ຍິງ"}</td>
                <td className="py-3 px-4 text-slate-700">{data.tel}</td>
                <td
                  className={`py-3 px-4 ${
                    data.status === "PENDING"
                      ? "text-amber-600"
                      : data.status === "APPROVED"
                      ? "text-green-600"
                      : "text-red-600"
                  } font-bold`}
                >
                  {data.status}
                </td>
                <td>
                  <div className="flex items-center justify-center gap-1.5">
                    <button
                      onClick={() => setSelected(data)}
                      className="transform cursor-pointer bg-indigo-600 transition duration-200 hover:scale-95 text-white px-3 py-2 rounded-md hover:bg-indigo-800"
                    >
                      {data.status === "PENDING" ? "ກວດສອບ" : "ວິວ"}
                    </button>
                  </div>
                </td>
              </tr>
            )
          }
        </TableComponent>

        <MechanicDetailModal
          open={!!selected}
          data={selected}
          onClose={() => setSelected(null)}
          onApprove={async (id: string) => {
            if (!selected) return;
            const waTab = window.open("", "_blank");
            try {
              await ApproveMechanic(id);
              const url = buildWhatsAppLink(selected.tel, id);
              if (waTab) waTab.location.href = url;
              else window.open(url, "_blank");
              setSelected(null);
            } catch (err) {
              waTab?.close();
              throw err;
            }
          }}
          onReject={async (id: string, remark: string) => {
            if (!selected) return;
            const waTab = window.open("", "_blank");
            try {
              await RejectMechanic(id, remark);
              const url = buildWhatsAppRejectLink(selected.tel, id, remark);
              if (waTab) waTab.location.href = url;
              else window.open(url, "_blank");
              setSelected(null);
            } catch (err) {
              waTab?.close();
              throw err;
            }
          }}
        />
      </NavbarSidebar>
    </ProtectedRoute>
  );
}