"use client";
import { useEffect, useState } from "react";
import {
  X,
  Phone,
  Mail,
  MapPin,
  Home,
  Cake,
  Briefcase,
  Wrench,
  Award,
  IdCard,
  CalendarDays,
  FileText,
  Images,
  CheckCircle2,
  XCircle,
  UserRound,
  Clock,
  ZoomIn,
} from "lucide-react";
import { formatDateTime } from "@/utils/formating";
import { Mechanic } from "@/@types/Mechanic";

type DateLike = Date | string | null | undefined;

interface Props {
  open: boolean;
  data: Mechanic | null;
  onClose: () => void;
  onApprove?: (id: string) => void | Promise<void>;
  onReject?: (id: string, remark: string) => void | Promise<void>;
}

const STATUS_STYLE: Record<string, { label: string; cls: string }> = {
  PENDING: { label: "ລໍຖ້າອະນຸມັດ", cls: "bg-amber-100 text-amber-700 ring-amber-200" },
  APPROVED: { label: "ອະນຸມັດແລ້ວ", cls: "bg-emerald-100 text-emerald-700 ring-emerald-200" },
  REJECTED: { label: "ຖືກປະຕິເສດ", cls: "bg-red-100 text-red-700 ring-red-200" },
};

const DOC_TYPE: Record<string, string> = {
  CARD_ID: "ບັດປະຈຳຕົວ",
  PASSPORT: "ໜັງສືຜ່ານແດນ",
  FAMILY_BOOK: "ສຳມະໂນຄົວ",
};

const GENDER: Record<string, string> = { MALE: "ຊາຍ", FEMALE: "ຍິງ" };

const toISO = (v: DateLike) => {
  if (!v) return "";
  const d = new Date(v);
  return isNaN(d.getTime()) ? "" : d.toISOString();
};

const formatDate = (v?: DateLike) => {
  if (!v) return "-";
  const d = new Date(v);
  if (isNaN(d.getTime())) return "-";
  return `${String(d.getUTCDate()).padStart(2, "0")}/${String(d.getUTCMonth() + 1).padStart(2, "0")}/${d.getUTCFullYear()}`;
};

const calcAge = (v?: DateLike) => {
  if (!v) return null;
  const b = new Date(v);
  if (isNaN(b.getTime())) return null;
  const now = new Date();
  let age = now.getFullYear() - b.getUTCFullYear();
  const m = now.getMonth() - b.getUTCMonth();
  if (m < 0 || (m === 0 && now.getDate() < b.getUTCDate())) age--;
  return age;
};

function Section({
  icon,
  title,
  children,
}: {
  icon: React.ReactNode;
  title: string;
  children: React.ReactNode;
}) {
  return (
    <section className="rounded-xl border border-slate-200 bg-white p-4 shadow-sm">
      <h3 className="mb-3 flex items-center gap-2 text-sm font-semibold text-slate-800">
        <span className="flex h-7 w-7 items-center justify-center rounded-lg bg-red-50 text-red-600">
          {icon}
        </span>
        {title}
      </h3>
      {children}
    </section>
  );
}

function Field({
  label,
  value,
  icon,
}: {
  label: string;
  value?: React.ReactNode;
  icon?: React.ReactNode;
}) {
  return (
    <div className="min-w-0">
      <p className="mb-0.5 flex items-center gap-1 text-xs text-slate-400">
        {icon}
        {label}
      </p>
      <div className="break-words text-sm font-medium text-slate-700">
        {value === undefined || value === null || value === "" ? "-" : value}
      </div>
    </div>
  );
}

function ImageThumb({
  src,
  alt,
  onOpen,
  className = "h-28 w-full",
}: {
  src: string;
  alt: string;
  onOpen: (src: string) => void;
  className?: string;
}) {
  return (
    <button
      type="button"
      onClick={() => onOpen(src)}
      className={`group relative overflow-hidden rounded-lg border border-slate-200 bg-slate-50 ${className}`}
    >
      {/* eslint-disable-next-line @next/next/no-img-element */}
      <img src={src} alt={alt} className="h-full w-full object-cover transition duration-300 group-hover:scale-105" />
      <span className="absolute inset-0 flex items-center justify-center bg-black/0 text-white opacity-0 transition group-hover:bg-black/40 group-hover:opacity-100">
        <ZoomIn size={20} />
      </span>
    </button>
  );
}

export default function MechanicDetailModal({ open, data, onClose, onApprove, onReject }: Props) {
  const [preview, setPreview] = useState<string | null>(null);
  const [rejecting, setRejecting] = useState(false);
  const [remark, setRemark] = useState("");
  const [submitting, setSubmitting] = useState<"approve" | "reject" | null>(null);

  useEffect(() => {
    if (!open) return;
    setRejecting(false);
    setRemark("");
    setPreview(null);
  }, [open, data?.id]);

  useEffect(() => {
    if (!open) return;
    const onKey = (e: KeyboardEvent) => {
      if (e.key === "Escape") {
        if (preview) setPreview(null);
        else onClose();
      }
    };
    document.addEventListener("keydown", onKey);
    const prev = document.body.style.overflow;
    document.body.style.overflow = "hidden";
    return () => {
      document.removeEventListener("keydown", onKey);
      document.body.style.overflow = prev;
    };
  }, [open, preview, onClose]);

  if (!open || !data) return null;

  const status = STATUS_STYLE[data.status] ?? { label: data.status, cls: "bg-slate-100 text-slate-700 ring-slate-200" };
  const age = calcAge(data.birth);
  const canDecide = data.status !== "APPROVED";

  const handleApprove = async () => {
    if (!onApprove || !data.id) return;
    try {
      setSubmitting("approve");
      await onApprove(data.id);
    } finally {
      setSubmitting(null);
    }
  };

  const handleReject = async () => {
    if (!onReject || !data.id || !remark.trim()) return;
    try {
      setSubmitting("reject");
      await onReject(data.id, remark.trim());
    } finally {
      setSubmitting(null);
    }
  };

  return (
    <>
      <div
        className="fixed inset-0 z-50 flex items-center justify-center bg-slate-900/60 p-3 backdrop-blur-sm sm:p-6"
        onClick={onClose}
      >
        <div
          role="dialog"
          aria-modal="true"
          onClick={(e) => e.stopPropagation()}
          className="flex max-h-[92vh] w-full max-w-4xl flex-col overflow-hidden rounded-2xl bg-slate-50 shadow-2xl"
        >
          {/* Header */}
          <div className="relative bg-gradient-to-r from-indigo-800 via-indigo-900 to-indigo-950 px-5 pb-5 pt-5 text-white sm:px-7">
            <button
              onClick={onClose}
              aria-label="close"
              className="absolute right-4 top-4 rounded-full bg-white/15 p-1.5 transition hover:bg-white/30"
            >
              <X size={18} />
            </button>
            <div className="flex flex-col items-center gap-4 sm:flex-row sm:items-center">
              <div className="h-24 w-24 shrink-0 overflow-hidden rounded-full border-4 border-white/70 bg-white/20 shadow-lg">
                {data.profile ? (
                  <button type="button" className="h-full w-full" onClick={() => setPreview(data.profile!)}>
                    {/* eslint-disable-next-line @next/next/no-img-element */}
                    <img src={data.profile} alt="profile" className="h-full w-full object-cover" />
                  </button>
                ) : (
                  <div className="flex h-full w-full items-center justify-center">
                    <UserRound size={40} />
                  </div>
                )}
              </div>
              <div className="min-w-0 text-center sm:text-left">
                <p className="text-xs uppercase tracking-widest text-white/70">
                  ລະຫັດ #{data.id?.toUpperCase()}
                </p>
                <h2 className="mt-1 text-2xl font-bold leading-tight">
                  {data.laoName} {data.laoLastName}
                </h2>
                <p className="text-sm text-white/80">
                  {data.engName} {data.engLastName}
                </p>
                <div className="mt-3 flex flex-wrap items-center justify-center gap-2 sm:justify-start">
                  <span className={`rounded-full px-3 py-1 text-xs font-semibold ring-1 ${status.cls}`}>
                    {status.label}
                  </span>
                  {data.job?.name && (
                    <span className="flex items-center gap-1 rounded-full bg-white/20 px-3 py-1 text-xs font-medium">
                      <Wrench size={12} /> {data.job.name}
                    </span>
                  )}
                  <span
                    className={`rounded-full px-3 py-1 text-xs font-medium ${
                      data.isActive ? "bg-white/20" : "bg-black/30"
                    }`}
                  >
                    {data.isActive ? "ເປີດໃຊ້ງານ" : "ປິດໃຊ້ງານ"}
                  </span>
                </div>
              </div>
            </div>
          </div>

          {/* Body */}
          <div className="flex-1 space-y-4 overflow-y-auto p-4 sm:p-6">
            {data.status === "REJECTED" && data.rejectedRemark && (
              <div className="flex gap-3 rounded-xl border border-red-200 bg-red-50 p-4 text-sm text-red-700">
                <XCircle size={18} className="mt-0.5 shrink-0" />
                <div>
                  <p className="font-semibold">ເຫດຜົນທີ່ປະຕິເສດ</p>
                  <p className="mt-0.5">{data.rejectedRemark}</p>
                </div>
              </div>
            )}

            <div className="grid gap-4 md:grid-cols-2">
              <Section icon={<UserRound size={15} />} title="ຂໍ້ມູນສ່ວນຕົວ">
                <div className="grid grid-cols-2 gap-3">
                  <Field label="ເພດ" value={GENDER[data.gender] ?? data.gender} />
                  <Field
                    label="ວັນເກີດ"
                    icon={<Cake size={12} />}
                    value={`${formatDate(data.birth)}${age !== null ? ` (${age} ປີ)` : ""}`}
                  />
                  <Field label="ເບີໂທ" icon={<Phone size={12} />} value={data.tel} />
                  <Field label="ອີເມວ" icon={<Mail size={12} />} value={data.email} />
                </div>
              </Section>

              <Section icon={<MapPin size={15} />} title="ທີ່ຢູ່">
                <div className="space-y-3">
                  <Field label="ທີ່ຢູ່ປັດຈຸບັນ" icon={<Home size={12} />} value={data.presentAddress} />
                  <Field label="ບ້ານເກີດ" icon={<MapPin size={12} />} value={data.bornAddress} />
                </div>
              </Section>

              <Section icon={<Briefcase size={15} />} title="ຂໍ້ມູນການເຮັດວຽກ">
                <div className="grid grid-cols-2 gap-3">
                  <Field label="ອາຊີບ" value={data.job?.name} />
                  <Field label="ປະສົບການ" value={`${data.experience} ປີ`} />
                  <div className="col-span-2">
                    <Field label="ທັກສະ" value={data.skill} />
                  </div>
                </div>
              </Section>

              <Section icon={<IdCard size={15} />} title="ເອກະສານຢັ້ງຢືນຕົວຕົນ">
                <div className="grid grid-cols-2 gap-3">
                  <Field label="ປະເພດເອກະສານ" value={DOC_TYPE[String(data.documentType)] ?? String(data.documentType)} />
                  <Field label="ເລກທີ" value={data.documentNo} />
                  <Field label="ວັນອອກບັດ" icon={<CalendarDays size={12} />} value={formatDate(data.issueDate)} />
                  <Field label="ວັນໝົດອາຍຸ" icon={<CalendarDays size={12} />} value={formatDate(data.expiryDate)} />
                </div>
                {!!data.documentImage?.length && (
                  <div className="mt-3 grid grid-cols-2 gap-2">
                    {data.documentImage.map((src: any, i: any) => (
                      <ImageThumb key={i} src={src} alt={`document-${i}`} onOpen={setPreview} />
                    ))}
                  </div>
                )}
              </Section>
            </div>

            {(data.cv || data.certificate) && (
              <div className="grid gap-4 md:grid-cols-2">
                {data.cv && (
                  <Section icon={<FileText size={15} />} title="ປະຫວັດຫຍໍ້ (CV)">
                    <ImageThumb src={data.cv} alt="cv" onOpen={setPreview} className="h-40 w-full" />
                  </Section>
                )}
                {data.certificate && (
                  <Section icon={<Award size={15} />} title="ໃບຢັ້ງຢືນ / ໃບຮັບຮອງ">
                    <ImageThumb src={data.certificate} alt="certificate" onOpen={setPreview} className="h-40 w-full" />
                  </Section>
                )}
              </div>
            )}

            {!!data.portfolio?.length && (
              <Section icon={<Images size={15} />} title="ຜົນງານ (Portfolio)">
                <div className="grid grid-cols-2 gap-2 sm:grid-cols-4">
                  {data.portfolio.map((src: any, i: any) => (
                    <ImageThumb key={i} src={src} alt={`portfolio-${i}`} onOpen={setPreview} />
                  ))}
                </div>
              </Section>
            )}

            {/* ສະແດງຂໍ້ມູນ user ສະເພາະເມື່ອມີຄ່າ (ບໍ່ເປັນ null) */}
            {data.user && (
              <Section icon={<UserRound size={15} />} title="ບັນຊີຜູ້ໃຊ້">
                <div className="grid grid-cols-2 gap-3">
                  <Field label="User ID" value={data.userId ?? data.user?.id} />
                </div>
              </Section>
            )}

            <Section icon={<Clock size={15} />} title="ຂໍ້ມູນລະບົບ">
              <div className="grid grid-cols-2 gap-3">
                <Field label="ສະໝັກເມື່ອ" value={formatDateTime(toISO(data.createdAt))} />
                <Field label="ແກ້ໄຂຫຼ້າສຸດ" value={formatDateTime(toISO(data.updatedAt))} />
              </div>
            </Section>
          </div>

          {/* Footer */}
          <div className="border-t border-slate-200 bg-white px-4 py-4 sm:px-6">
            {canDecide && rejecting ? (
              <div className="space-y-3">
                <label className="block text-sm font-medium text-slate-700">
                  ເຫດຜົນທີ່ປະຕິເສດ <span className="text-red-600">*</span>
                </label>
                <textarea
                  autoFocus
                  rows={3}
                  value={remark}
                  onChange={(e) => setRemark(e.target.value)}
                  placeholder="ລະບຸເຫດຜົນທີ່ປະຕິເສດ..."
                  className="w-full resize-none rounded-lg border border-slate-300 p-3 text-slate-700 placeholder:text-slate-400 transition focus:border-red-600 focus:outline-none focus:ring-2 focus:ring-red-600/20"
                />
                <div className="flex justify-end gap-2">
                  <button
                    onClick={() => setRejecting(false)}
                    disabled={submitting !== null}
                    className="rounded-lg border border-slate-300 px-4 py-2 text-slate-600 transition hover:bg-slate-100"
                  >
                    ຍ້ອນກັບ
                  </button>
                  <button
                    onClick={handleReject}
                    disabled={!remark.trim() || submitting !== null}
                    className="flex items-center gap-2 rounded-lg bg-red-600 px-4 py-2 font-medium text-white transition hover:bg-red-700 disabled:cursor-not-allowed disabled:opacity-50"
                  >
                    <XCircle size={18} />
                    {submitting === "reject" ? "ກຳລັງດຳເນີນການ..." : "ຢືນຢັນປະຕິເສດ"}
                  </button>
                </div>
              </div>
            ) : (
              <div className="flex flex-col-reverse gap-2 sm:flex-row sm:items-center sm:justify-end">
                <button
                  onClick={onClose}
                  className="rounded-lg border border-slate-300 px-4 py-2 text-slate-600 transition hover:bg-slate-100"
                >
                  ປິດ
                </button>
                {canDecide && (
                  <>
                    {data.status !== "REJECTED" && (
                      <button 
                        onClick={() => setRejecting(true)}
                        disabled={submitting !== null}
                        className={`${data.status !== "PENDING"? "hidden": ""} flex items-center justify-center gap-2 rounded-lg border border-red-200 bg-red-50 px-5 py-2 font-medium text-red-600 transition hover:bg-red-100`}
                      >
                        <XCircle size={18} /> ປະຕິເສດ
                      </button>
                    )}
                    <button
                      onClick={handleApprove}
                      disabled={submitting !== null}
                      className="flex items-center justify-center gap-2 rounded-lg bg-emerald-600 px-5 py-2 font-medium text-white shadow transition hover:bg-emerald-700 disabled:opacity-60"
                    >
                      <CheckCircle2 size={18} />
                      {submitting === "approve" ? "ກຳລັງດຳເນີນການ..." : "ອະນຸມັດ"}
                    </button>
                  </>
                )}
              </div>
            )}
          </div>
        </div>
      </div>

      {/* Image lightbox */}
      {preview && (
        <div
          className="fixed inset-0 z-[60] flex items-center justify-center bg-black/85 p-4"
          onClick={() => setPreview(null)}
        >
          <button
            className="absolute right-5 top-5 rounded-full bg-white/20 p-2 text-white hover:bg-white/30"
            onClick={() => setPreview(null)}
          >
            <X size={20} />
          </button>
          {/* eslint-disable-next-line @next/next/no-img-element */}
          <img
            src={preview}
            alt="preview"
            onClick={(e) => e.stopPropagation()}
            className="max-h-full max-w-full rounded-lg object-contain shadow-2xl"
          />
        </div>
      )}
    </>
  );
}