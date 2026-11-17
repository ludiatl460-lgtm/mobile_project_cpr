"use client";

import { useEffect, useState, type FormEvent, type ReactNode } from "react";
import {
  X,
  User,
  Phone,
  Mail,
  MapPin,
  Briefcase,
  IdCard,
  FileText,
  CheckCircle2,
  Loader2,
  CalendarDays,
  Award,
  Camera,
  Upload,
  ImagePlus,
  Trash2,
  type LucideIcon,
} from "lucide-react";
import { LAO_ADDRESS, LAO_PROVINCES } from "@/data/laoAddress";
import { UseJob } from "@/hooks/UseJob";
const GENDERS = [
  { value: "MALE", label: "ຊາຍ" },
  { value: "FEMALE", label: "ຍິງ" },
];

const DOCUMENT_TYPES = [
  { value: "CARD_ID", label: "ບັດປະຈຳຕົວ" },
  { value: "PASSPORT", label: "ໜັງສືຜ່ານແດນ" },
  { value: "FAMILY_BOOK", label: "ສຳມະໂນຄົວ" },
];

const MAX_PORTFOLIO = 6;
const MAX_DOCUMENT_IMAGE = 20;
const MAX_FILE_MB = 10; // ຂະໜາດໄຟລ໌ສູງສຸດຕໍ່ 1 ໄຟລ໌ (Cloudinary free = 10MB)

type Address = { province: string; district: string; village: string };

type FormState = {
  laoName: string;
  laoLastName: string;
  engName: string;
  engLastName: string;
  gender: string;
  birth: string; // yyyy-mm-dd
  present: Address;
  born: Address;
  jobId: string;
  skill: string;
  experience: string;
  documentType: string;
  documentNo: string;
  issueDate: string;
  expiryDate: string;
  email: string;
  tel: string;
  agree: boolean;
};

type FilesState = {
  profile: File | null;
  cv: File | null;
  certificate: File | null;
  portfolio: File[];
  documentImage: File[];
};

type ErrorKey =
  | Exclude<keyof FormState, "present" | "born">
  | "present"
  | "born"
  | "profile"
  | "portfolio"
  | "documentImage";

type Errors = Partial<Record<ErrorKey, string>>;

const emptyAddress: Address = { province: "", district: "", village: "" };

const initialForm: FormState = {
  laoName: "",
  laoLastName: "",
  engName: "",
  engLastName: "",
  gender: "",
  birth: "",
  present: emptyAddress,
  born: emptyAddress,
  jobId: "",
  skill: "",
  experience: "",
  documentType: "CARD_ID",
  documentNo: "",
  issueDate: "",
  expiryDate: "",
  email: "",
  tel: "",
  agree: false,
};

const initialFiles: FilesState = {
  profile: null,
  cv: null,
  certificate: null,
  portfolio: [],
  documentImage: [],
};

/* ===================== Backend API ===================== */

const API_URL = process.env.NEXT_PUBLIC_API_URL;

/* ===================== Cloudinary ===================== */

// ຄ່າຈາກ .env.local (ຖ້າບໍ່ມີ ຈະໃຊ້ຄ່າ default ຂ້າງລຸ່ມ)
const CLOUD_NAME = process.env.NEXT_PUBLIC_CLOUDINARY_CLOUD_NAME;
const UPLOAD_PRESET = process.env.NEXT_PUBLIC_CLOUDINARY_UPLOAD_PRESET;

// ໂຟລເດີຫຼັກ (ຕົງກັບ Asset folder ໃນ preset) + ໂຟລເດີຍ່ອຍຕາມປະເພດ
const BASE_FOLDER = "image_kyc";

// ອັບໂຫຼດໄຟລ໌ຂຶ້ນ Cloudinary ແລ້ວສົ່ງ secure_url ກັບຄືນ
async function uploadFile(file: File, subFolder = ""): Promise<string> {
  if (!CLOUD_NAME || !UPLOAD_PRESET) {
    throw new Error("ຍັງບໍ່ໄດ້ຕັ້ງຄ່າ Cloudinary");
  }

  const fd = new FormData();
  fd.append("file", file);
  fd.append("upload_preset", UPLOAD_PRESET);
  fd.append("folder", subFolder ? `${BASE_FOLDER}/${subFolder}` : BASE_FOLDER);

  const res = await fetch(
    `https://api.cloudinary.com/v1_1/${CLOUD_NAME}/auto/upload`,
    { method: "POST", body: fd }
  );
  const data = await res.json().catch(() => null);

  if (!res.ok || !data?.secure_url) {
    throw new Error(data?.error?.message ?? `ອັບໂຫຼດ ${file.name} ບໍ່ສຳເລັດ`);
  }
  return data.secure_url as string;
}

/* ===================== Helpers ===================== */

const toIso = (date: string) => `${date}T00:00:00.000Z`;

// ຕັດຄຳນຳໜ້າ (ບ້ານ/ເມືອງ/ແຂວງ) ອອກກ່ອນ ເພື່ອບໍ່ໃຫ້ຊ້ຳ ເຊັ່ນ "ບ້ານ ບ້ານ ໜອງນາກ"
const stripPrefix = (value: string, prefix: string) =>
  value.trim().replace(new RegExp(`^${prefix}\\s*`), "");

// ຮວມທີ່ຢູ່ເປັນຂໍ້ຄວາມ: "ບ້ານ ໜອງນາກ, ເມືອງ ໂພນໂຮງ, ແຂວງ ວຽງຈັນ"
const formatAddress = (a: Address) => {
  const village = stripPrefix(a.village, "ບ້ານ");
  const district = stripPrefix(a.district, "ເມືອງ");
  const province = stripPrefix(a.province, "ແຂວງ");

  return [
    village && `ບ້ານ ${village}`,
    district && `ເມືອງ ${district}`,
    province && `ແຂວງ ${province}`,
  ]
    .filter(Boolean)
    .join(", ");
};

const inputCls =
  "w-full rounded-xl border border-indigo-100 bg-white px-4 py-3 text-indigo-950 placeholder:text-gray-400 outline-none transition focus:border-red-500 focus:ring-4 focus:ring-red-100 disabled:cursor-not-allowed disabled:bg-gray-50 disabled:text-gray-400";

/* ===================== UI ຍ່ອຍ ===================== */

function Section({ title, children }: { title: string; children: ReactNode }) {
  return (
    <div className="space-y-5">
      <h4 className="flex items-center gap-2 border-b border-indigo-50 pb-2 text-base font-bold text-indigo-950">
        <span className="h-5 w-1.5 rounded-full bg-red-600" />
        {title}
      </h4>
      {children}
    </div>
  );
}

function Field({
  label,
  icon: Icon,
  required,
  error,
  children,
}: {
  label: string;
  icon: LucideIcon;
  required?: boolean;
  error?: string;
  children: ReactNode;
}) {
  return (
    <label className="block">
      <span className="mb-1.5 flex items-center gap-1.5 text-sm font-semibold text-indigo-950">
        <Icon className="h-4 w-4 text-red-600" />
        {label}
        {required && <span className="text-red-600">*</span>}
      </span>
      {children}
      {error && <span className="mt-1 block text-sm text-red-600">{error}</span>}
    </label>
  );
}

function FileField({
  label,
  icon: Icon,
  accept,
  file,
  required,
  error,
  hint,
  onChange,
}: {
  label: string;
  icon: LucideIcon;
  accept: string;
  file: File | null;
  required?: boolean;
  error?: string;
  hint?: string;
  onChange: (f: File | null) => void;
}) {
  return (
    <div>
      <span className="mb-1.5 flex items-center gap-1.5 text-sm font-semibold text-indigo-950">
        <Icon className="h-4 w-4 text-red-600" />
        {label}
        {required && <span className="text-red-600">*</span>}
      </span>
      <label className="flex cursor-pointer items-center gap-3 rounded-xl border border-dashed border-indigo-200 bg-indigo-50/40 px-4 py-3 transition hover:border-red-300 hover:bg-red-50/40">
        <Upload className="h-5 w-5 shrink-0 text-indigo-400" />
        <span className="min-w-0 flex-1 truncate text-sm text-gray-600">
          {file ? file.name : hint ?? "ເລືອກໄຟລ໌"}
        </span>
        {file && (
          <button
            type="button"
            onClick={(e) => {
              e.preventDefault();
              onChange(null);
            }}
            aria-label="ລຶບໄຟລ໌"
            className="rounded-full p-1 text-red-600 hover:bg-red-100"
          >
            <X className="h-4 w-4" />
          </button>
        )}
        <input
          type="file"
          accept={accept}
          className="hidden"
          onChange={(e) => {
            onChange(e.target.files?.[0] ?? null);
            e.target.value = "";
          }}
        />
      </label>
      {error && <span className="mt-1 block text-sm text-red-600">{error}</span>}
    </div>
  );
}

function Thumb({ file, onRemove }: { file: File; onRemove: () => void }) {
  const [url, setUrl] = useState("");
  useEffect(() => {
    const u = URL.createObjectURL(file);
    setUrl(u);
    return () => URL.revokeObjectURL(u);
  }, [file]);

  return (
    <div className="group relative aspect-square overflow-hidden rounded-xl ring-1 ring-indigo-100">
      {/* eslint-disable-next-line @next/next/no-img-element */}
      {url && <img src={url} alt={file.name} className="h-full w-full object-cover" />}
      <button
        type="button"
        onClick={onRemove}
        aria-label="ລຶບຮູບ"
        className="absolute right-1 top-1 inline-flex h-7 w-7 items-center justify-center rounded-full bg-red-600 text-white shadow transition hover:bg-red-700"
      >
        <Trash2 className="h-4 w-4" />
      </button>
    </div>
  );
}

// ອັບໂຫຼດຫຼາຍຮູບ (ໃຊ້ທັງຜົນງານ ແລະ ຮູບເອກະສານ)
function MultiImageField({
  label,
  icon: Icon,
  files,
  max,
  required,
  error,
  onAdd,
  onRemove,
}: {
  label: string;
  icon: LucideIcon;
  files: File[];
  max: number;
  required?: boolean;
  error?: string;
  onAdd: (list: FileList | null) => void;
  onRemove: (i: number) => void;
}) {
  return (
    <div>
      <span className="mb-1.5 flex items-center gap-1.5 text-sm font-semibold text-indigo-950">
        <Icon className="h-4 w-4 text-red-600" />
        {label} (ສູງສຸດ {max} ຮູບ)
        {required && <span className="text-red-600">*</span>}
      </span>
      <div className="grid grid-cols-3 gap-3 sm:grid-cols-4 md:grid-cols-6">
        {files.map((f, i) => (
          <Thumb key={`${f.name}-${i}`} file={f} onRemove={() => onRemove(i)} />
        ))}
        {files.length < max && (
          <label className="flex aspect-square cursor-pointer flex-col items-center justify-center gap-1 rounded-xl border border-dashed border-indigo-200 bg-indigo-50/40 text-indigo-400 transition hover:border-red-300 hover:bg-red-50/40 hover:text-red-500">
            <ImagePlus className="h-6 w-6" />
            <span className="text-xs font-medium">ເພີ່ມຮູບ</span>
            <input
              type="file"
              accept="image/*"
              multiple
              className="hidden"
              onChange={(e) => {
                onAdd(e.target.files);
                e.target.value = "";
              }}
            />
          </label>
        )}
      </div>
      {error && <span className="mt-1 block text-sm text-red-600">{error}</span>}
    </div>
  );
}

// ເລືອກ ແຂວງ → ເມືອງ → ປ້ອນບ້ານ
function AddressPicker({
  label,
  value,
  error,
  onChange,
}: {
  label: string;
  value: Address;
  error?: string;
  onChange: (a: Address) => void;
}) {
  const districts = value.province ? LAO_ADDRESS[value.province] ?? [] : [];

  return (
    <div className="rounded-2xl border border-indigo-100 bg-indigo-50/30 p-4">
      <span className="mb-3 flex items-center gap-1.5 text-sm font-bold text-indigo-950">
        <MapPin className="h-4 w-4 text-red-600" />
        {label} <span className="text-red-600">*</span>
      </span>
      <div className="grid gap-4 sm:grid-cols-3">
        <label className="block">
          <span className="mb-1 block text-xs font-semibold text-gray-600">1. ແຂວງ</span>
          <select
            className={inputCls}
            value={value.province}
            // ປ່ຽນແຂວງ → ລ້າງເມືອງ
            onChange={(e) =>
              onChange({ ...value, province: e.target.value, district: "" })
            }
          >
            <option value="">-- ເລືອກແຂວງ --</option>
            {LAO_PROVINCES.map((p) => (
              <option key={p} value={p}>
                {p}
              </option>
            ))}
          </select>
        </label>

        <label className="block">
          <span className="mb-1 block text-xs font-semibold text-gray-600">2. ເມືອງ</span>
          <select
            className={inputCls}
            value={value.district}
            disabled={!value.province}
            onChange={(e) => onChange({ ...value, district: e.target.value })}
          >
            <option value="">
              {value.province ? "-- ເລືອກເມືອງ --" : "ເລືອກແຂວງກ່ອນ"}
            </option>
            {districts.map((d) => (
              <option key={d} value={d}>
                {d}
              </option>
            ))}
          </select>
        </label>

        <label className="block">
          <span className="mb-1 block text-xs font-semibold text-gray-600">3. ບ້ານ</span>
          <input
            className={inputCls}
            value={value.village}
            disabled={!value.district}
            onChange={(e) => onChange({ ...value, village: e.target.value })}
            placeholder={value.district ? "ປ້ອນຊື່ບ້ານ" : "ເລືອກເມືອງກ່ອນ"}
          />
        </label>
      </div>
      {error && <span className="mt-2 block text-sm text-red-600">{error}</span>}
    </div>
  );
}

/* ===================== Modal ===================== */

type Props = { open: boolean; onClose: () => void };

export default function RegisterFormModal({ open, onClose }: Props) {
  const [form, setForm] = useState<FormState>(initialForm);
  const [files, setFiles] = useState<FilesState>(initialFiles);
  const [errors, setErrors] = useState<Errors>({});
  const [loading, setLoading] = useState(false);
  const [submitError, setSubmitError] = useState("");
  const [done, setDone] = useState(false);
  const [visible, setVisible] = useState(false);
  const [profileUrl, setProfileUrl] = useState("");
  const { jobs, error, isLoading } = UseJob();
  // ຮູບຕົວຢ່າງຂອງໂປຣໄຟລ໌
  useEffect(() => {
    if (!files.profile) {
      setProfileUrl("");
      return;
    }
    const u = URL.createObjectURL(files.profile);
    setProfileUrl(u);
    return () => URL.revokeObjectURL(u);
  }, [files.profile]);

  // animation + ລັອກເລື່ອນໜ້າ + Esc
  useEffect(() => {
    if (!open) {
      setVisible(false);
      return;
    }
    requestAnimationFrame(() => setVisible(true));
    const prev = document.body.style.overflow;
    document.body.style.overflow = "hidden";
    const onKey = (e: KeyboardEvent) => e.key === "Escape" && handleClose();
    window.addEventListener("keydown", onKey);
    return () => {
      document.body.style.overflow = prev;
      window.removeEventListener("keydown", onKey);
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [open]);

  const handleClose = () => {
    setVisible(false);
    setTimeout(() => {
      onClose();
      setForm(initialForm);
      setFiles(initialFiles);
      setErrors({});
      setSubmitError("");
      setDone(false);
      setLoading(false);
    }, 250);
  };

  const set = <K extends keyof FormState>(key: K, value: FormState[K]) => {
    setForm((f) => ({ ...f, [key]: value }));
    setErrors((e) => ({ ...e, [key]: undefined }));
  };

  const setFile = (key: "profile" | "cv" | "certificate", f: File | null) => {
    setFiles((s) => ({ ...s, [key]: f }));
    setErrors((e) => ({ ...e, [key]: undefined }));
  };

  const addImages = (
    key: "portfolio" | "documentImage",
    max: number,
    list: FileList | null
  ) => {
    if (!list || list.length === 0) return;
    // ຕ້ອງ copy ເປັນ array ທັນທີ ກ່ອນ input ຖືກ reset (FileList ເປັນຂອງສົດ)
    const picked = Array.from(list).filter((f) => f.type.startsWith("image/"));
    if (picked.length === 0) return;
    setFiles((s) => ({
      ...s,
      [key]: [...s[key], ...picked].slice(0, max),
    }));
    setErrors((e) => ({ ...e, [key]: undefined }));
  };

  const removeImage = (key: "portfolio" | "documentImage", i: number) =>
    setFiles((s) => ({ ...s, [key]: s[key].filter((_, idx) => idx !== i) }));

  /* ---------- Validate ---------- */
  const validate = () => {
    const e: Errors = {};
    const enRe = /^[A-Za-z][A-Za-z\s.'-]*$/;

    if (!form.laoName.trim()) e.laoName = "ກະລຸນາປ້ອນຊື່ (ລາວ)";
    if (!form.laoLastName.trim()) e.laoLastName = "ກະລຸນາປ້ອນນາມສະກຸນ (ລາວ)";
    if (!form.engName.trim()) e.engName = "ກະລຸນາປ້ອນຊື່ (ອັງກິດ)";
    else if (!enRe.test(form.engName.trim())) e.engName = "ໃຊ້ຕົວອັກສອນອັງກິດເທົ່ານັ້ນ";
    if (!form.engLastName.trim()) e.engLastName = "ກະລຸນາປ້ອນນາມສະກຸນ (ອັງກິດ)";
    else if (!enRe.test(form.engLastName.trim())) e.engLastName = "ໃຊ້ຕົວອັກສອນອັງກິດເທົ່ານັ້ນ";

    if (!form.gender) e.gender = "ກະລຸນາເລືອກເພດ";

    if (!form.birth) e.birth = "ກະລຸນາເລືອກວັນເດືອນປີເກີດ";
    else {
      const b = new Date(form.birth);
      const limit = new Date();
      limit.setFullYear(limit.getFullYear() - 18);
      if (b > limit) e.birth = "ຜູ້ສະໝັກຕ້ອງມີອາຍຸ 18 ປີຂຶ້ນໄປ";
    }

    const addrOk = (a: Address) => a.province && a.district && a.village.trim();
    if (!addrOk(form.present)) e.present = "ກະລຸນາເລືອກແຂວງ, ເມືອງ ແລະ ປ້ອນບ້ານໃຫ້ຄົບ";
    if (!addrOk(form.born)) e.born = "ກະລຸນາເລືອກແຂວງ, ເມືອງ ແລະ ປ້ອນບ້ານໃຫ້ຄົບ";

    if (!form.jobId) e.jobId = "ກະລຸນາເລືອກປະເພດງານ";
    if (!form.skill.trim()) e.skill = "ກະລຸນາປ້ອນທັກສະ";
    if (form.experience === "" || Number(form.experience) < 0)
      e.experience = "ກະລຸນາປ້ອນຈຳນວນປີປະສົບການ";

    if (!form.documentNo.trim() || form.documentNo.trim().length < 5)
      e.documentNo = "ເລກເອກະສານບໍ່ຖືກຕ້ອງ";
    if (!form.issueDate) e.issueDate = "ກະລຸນາເລືອກວັນອອກບັດ";
    if (!form.expiryDate) e.expiryDate = "ກະລຸນາເລືອກວັນໝົດອາຍຸ";
    else if (form.issueDate && form.expiryDate <= form.issueDate)
      e.expiryDate = "ວັນໝົດອາຍຸຕ້ອງຫຼັງວັນອອກບັດ";
    else if (new Date(form.expiryDate) < new Date()) e.expiryDate = "ເອກະສານໝົດອາຍຸແລ້ວ";

    if (files.documentImage.length === 0)
      e.documentImage = "ກະລຸນາອັບໂຫຼດຮູບເອກະສານຢ່າງໜ້ອຍ 1 ຮູບ";

    if (!/^\S+@\S+\.\S+$/.test(form.email.trim())) e.email = "ອີເມວບໍ່ຖືກຕ້ອງ";
    if (form.tel.replace(/\D/g, "").length < 8) e.tel = "ເບີໂທບໍ່ຖືກຕ້ອງ";

    if (!files.profile) e.profile = "ກະລຸນາເລືອກຮູບໂປຣໄຟລ໌";

    // ກວດຂະໜາດໄຟລ໌ກ່ອນອັບໂຫຼດ
    const maxBytes = MAX_FILE_MB * 1024 * 1024;
    const tooBig = (f: File | null) => !!f && f.size > maxBytes;
    const sizeMsg = `ໄຟລ໌ໃຫຍ່ເກີນ ${MAX_FILE_MB}MB`;
    if (tooBig(files.profile)) e.profile = sizeMsg;
    if (files.portfolio.some(tooBig)) e.portfolio = sizeMsg;
    if (files.documentImage.some(tooBig)) e.documentImage = sizeMsg;

    if (!form.agree) e.agree = "ກະລຸນາຍອມຮັບເງື່ອນໄຂ";

    setErrors(e);
    return Object.keys(e).length === 0;
  };

  /* ---------- Submit ---------- */
  const handleSubmit = async (ev: FormEvent) => {
    ev.preventDefault();
    setSubmitError("");
    if (!validate()) return;

    setLoading(true);
    try {
      // 1) ອັບໂຫຼດທຸກໄຟລ໌ຂຶ້ນ Cloudinary ກ່ອນ → ໄດ້ secure_url
      //    (ຖ້າໄຟລ໌ໃດລົ້ມເຫຼວ ຈະ throw ແລະ ບໍ່ສົ່ງຫາ backend)
      const [profile, cv, certificate, portfolio, documentImage] = await Promise.all([
        files.profile ? uploadFile(files.profile, "profile") : Promise.resolve(null),
        files.cv ? uploadFile(files.cv, "cv") : Promise.resolve(null),
        files.certificate ? uploadFile(files.certificate, "certificate") : Promise.resolve(null),
        Promise.all(files.portfolio.map((f) => uploadFile(f, "portfolio"))),
        Promise.all(files.documentImage.map((f) => uploadFile(f, "documents"))),
      ]);

      // 2) body ຕາມໂຄງສ້າງທີ່ backend ຕ້ອງການ (ມີແຕ່ URL)
      const payload = {
        laoName: form.laoName.trim(),
        laoLastName: form.laoLastName.trim(),
        engName: form.engName.trim(),
        engLastName: form.engLastName.trim(),
        gender: form.gender,
        birth: toIso(form.birth),
        presentAddress: formatAddress(form.present), // ບ້ານ ..., ເມືອງ ..., ແຂວງ ...
        bornAddress: formatAddress(form.born), // ບ້ານ ..., ເມືອງ ..., ແຂວງ ...
        jobId: form.jobId,
        skill: form.skill.trim(),
        cv,
        experience: Number(form.experience),
        portfolio,
        documentType: form.documentType,
        documentNo: form.documentNo.trim(),
        documentImage,
        issueDate: toIso(form.issueDate),
        expiryDate: toIso(form.expiryDate),
        certificate,
        status: "PENDING",
        rejectedRemark: null,
        userId: null, // ຈະມີຄ່າຫຼັງແອັດມິນອະນຸມັດ
        email: form.email.trim(),
        tel: form.tel.replace(/\D/g, ""),
        isActive: true,
        profile,
      };

      // 3) ສົ່ງໃຫ້ backend: POST {API_URL}/mechanic
      const res = await fetch(`${API_URL}/mechanic`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(payload),
      });

      if (!res.ok) {
        const err = await res.json().catch(() => null);
        throw new Error(
          err?.message || err?.error || `ສົ່ງໃບສະໝັກບໍ່ສຳເລັດ (${res.status})`
        );
      }

      setDone(true);
    } catch (err) {
      setSubmitError(
        err instanceof Error && err.message
          ? err.message
          : "ສົ່ງໃບສະໝັກບໍ່ສຳເລັດ ກະລຸນາລອງໃໝ່ອີກຄັ້ງ"
      );
    } finally {
      setLoading(false);
    }
  };

  if (!open) return null;

  return (
    <div
      role="dialog"
      aria-modal="true"
      aria-label="ຟອມສະໝັກເປັນຊ່າງ"
      onClick={handleClose}
      className={`fixed inset-0 z-[100] flex items-end justify-center bg-indigo-950/70 backdrop-blur-sm transition-opacity duration-300 sm:items-center sm:p-4 ${visible ? "opacity-100" : "opacity-0"
        }`}
    >
      <div
        onClick={(e) => e.stopPropagation()}
        className={`relative flex max-h-[94svh] w-full max-w-3xl flex-col overflow-hidden rounded-t-3xl bg-white shadow-2xl transition-all duration-300 sm:rounded-3xl ${visible ? "translate-y-0 scale-100" : "translate-y-6 scale-95"
          }`}
      >
        {/* ຫົວຟອມ */}
        <div className="relative shrink-0 bg-indigo-950 px-6 py-5 text-white">
          <div className="pointer-events-none absolute -right-10 -top-10 h-36 w-36 rounded-full bg-red-600/30 blur-3xl" />
          <h3 className="relative text-xl font-bold sm:text-2xl">ສະໝັກເປັນຊ່າງ</h3>
          <p className="relative mt-1 text-sm text-indigo-100/80">
            ກອກຂໍ້ມູນໃຫ້ຄົບຖ້ວນ ທີມງານຈະກວດສອບ ແລະ ຕິດຕໍ່ກັບ
          </p>
          <button
            onClick={handleClose}
            aria-label="ປິດຟອມ"
            className="absolute right-4 top-4 inline-flex h-9 w-9 items-center justify-center rounded-full bg-red-600 text-white transition hover:bg-red-500 active:scale-90"
          >
            <X className="h-5 w-5" strokeWidth={2.5} />
          </button>
        </div>

        {done ? (
          <div className="flex flex-col items-center px-6 py-14 text-center">
            <div className="flex h-20 w-20 items-center justify-center rounded-full bg-emerald-50">
              <CheckCircle2 className="h-12 w-12 text-emerald-600" />
            </div>
            <h4 className="mt-5 text-2xl font-bold text-indigo-950">ສົ່ງໃບສະໝັກສຳເລັດ!</h4>
            <p className="mt-2 max-w-sm text-gray-600">
              ສະຖານະ: <span className="font-semibold text-amber-600">ລໍຖ້າການອະນຸມັດ</span>.
              ທີມງານຈະກວດສອບຂໍ້ມູນ ແລະ ແຈ້ງຜົນຜ່ານເບີໂທ ຫຼື ອີເມວຂອງທ່ານ.
            </p>
            <button
              onClick={handleClose}
              className="mt-7 rounded-xl bg-red-600 px-8 py-3 font-semibold text-white shadow-lg shadow-red-600/25 transition hover:bg-red-700 active:scale-95"
            >
              ປິດ
            </button>
          </div>
        ) : (
          <form onSubmit={handleSubmit} noValidate className="flex min-h-0 flex-1 flex-col">
            <div className="flex-1 space-y-8 overflow-y-auto px-6 py-6">
              {/* ===== ຂໍ້ມູນສ່ວນຕົວ ===== */}
              <Section title="ຂໍ້ມູນສ່ວນຕົວ">
                {/* ຮູບໂປຣໄຟລ໌ */}
                <div className="flex items-center gap-4">
                  <div className="flex h-24 w-24 shrink-0 items-center justify-center overflow-hidden rounded-full bg-indigo-50 ring-2 ring-indigo-100">
                    {profileUrl ? (
                      // eslint-disable-next-line @next/next/no-img-element
                      <img src={profileUrl} alt="ໂປຣໄຟລ໌" className="h-full w-full object-cover" />
                    ) : (
                      <User className="h-10 w-10 text-indigo-300" />
                    )}
                  </div>
                  <div className="min-w-0 flex-1">
                    <span className="mb-1.5 flex items-center gap-1.5 text-sm font-semibold text-indigo-950">
                      <Camera className="h-4 w-4 text-red-600" />
                      ຮູບໂປຣໄຟລ໌ <span className="text-red-600">*</span>
                    </span>
                    <label className="inline-flex cursor-pointer items-center gap-2 rounded-xl bg-indigo-950 px-4 py-2.5 text-sm font-semibold text-white transition hover:bg-indigo-800 active:scale-95">
                      <Upload className="h-4 w-4" />
                      ເລືອກຮູບ
                      <input
                        type="file"
                        accept="image/*"
                        className="hidden"
                        onChange={(e) => {
                          setFile("profile", e.target.files?.[0] ?? null);
                          e.target.value = "";
                        }}
                      />
                    </label>
                    {errors.profile && (
                      <span className="mt-1 block text-sm text-red-600">{errors.profile}</span>
                    )}
                  </div>
                </div>

                <div className="grid gap-5 sm:grid-cols-2">
                  <Field label="ຊື່ (ລາວ)" icon={User} required error={errors.laoName}>
                    <input
                      className={inputCls}
                      value={form.laoName}
                      onChange={(e) => set("laoName", e.target.value)}
                      placeholder="ກອງ"
                    />
                  </Field>
                  <Field label="ນາມສະກຸນ (ລາວ)" icon={User} required error={errors.laoLastName}>
                    <input
                      className={inputCls}
                      value={form.laoLastName}
                      onChange={(e) => set("laoLastName", e.target.value)}
                      placeholder="ມະຫາ"
                    />
                  </Field>
                  <Field label="ຊື່ (ອັງກິດ)" icon={User} required error={errors.engName}>
                    <input
                      className={inputCls}
                      value={form.engName}
                      onChange={(e) => set("engName", e.target.value)}
                      placeholder="Kong"
                    />
                  </Field>
                  <Field label="ນາມສະກຸນ (ອັງກິດ)" icon={User} required error={errors.engLastName}>
                    <input
                      className={inputCls}
                      value={form.engLastName}
                      onChange={(e) => set("engLastName", e.target.value)}
                      placeholder="Maha"
                    />
                  </Field>
                </div>

                <div className="grid gap-5 sm:grid-cols-2">
                  <div>
                    <span className="mb-1.5 flex items-center gap-1.5 text-sm font-semibold text-indigo-950">
                      <User className="h-4 w-4 text-red-600" />
                      ເພດ <span className="text-red-600">*</span>
                    </span>
                    <div className="grid grid-cols-2 gap-2">
                      {GENDERS.map((g) => (
                        <button
                          type="button"
                          key={g.value}
                          aria-pressed={form.gender === g.value}
                          onClick={() => set("gender", g.value)}
                          className={`rounded-xl border px-4 py-3 text-sm font-semibold transition active:scale-95 ${form.gender === g.value
                              ? "border-red-600 bg-red-600 text-white shadow"
                              : "border-indigo-100 bg-white text-indigo-900 hover:border-red-300 hover:bg-red-50"
                            }`}
                        >
                          {g.label}
                        </button>
                      ))}
                    </div>
                    {errors.gender && (
                      <span className="mt-1 block text-sm text-red-600">{errors.gender}</span>
                    )}
                  </div>
                  <Field label="ວັນເດືອນປີເກີດ" icon={CalendarDays} required error={errors.birth}>
                    <input
                      type="date"
                      className={inputCls}
                      value={form.birth}
                      max={new Date().toISOString().slice(0, 10)}
                      onChange={(e) => set("birth", e.target.value)}
                    />
                  </Field>
                </div>
              </Section>

              {/* ===== ທີ່ຢູ່ ===== */}
              <Section title="ທີ່ຢູ່">
                <AddressPicker
                  label="ທີ່ຢູ່ປະຈຸບັນ"
                  value={form.present}
                  error={errors.present}
                  onChange={(a) => set("present", a)}
                />
                <AddressPicker
                  label="ບ້ານເກີດ"
                  value={form.born}
                  error={errors.born}
                  onChange={(a) => set("born", a)}
                />
              </Section>

              {/* ===== ອາຊີບ ===== */}
              <Section title="ທັກສະ ແລະ ປະສົບການ">
                <div className="grid gap-5 sm:grid-cols-2">
                  <Field label="ປະເພດງານ" icon={Briefcase} required error={errors.jobId}>
                    <select
                      className={inputCls}
                      value={form.jobId}
                      onChange={(e) => set("jobId", e.target.value)}
                    >
                      <option value="">-- ເລືອກປະເພດງານ --</option>
                      {
                        isLoading === true ? <option value="">ກຳລັງໂຫລດ....</option> : jobs.map((j) => (
                          <option key={j.id} value={j.id}>
                            {j.name}
                          </option>
                        ))
                      }
                    </select>
                  </Field>
                  <Field label="ປະສົບການ (ປີ)" icon={Award} required error={errors.experience}>
                    <input
                      type="number"
                      min={0}
                      max={60}
                      inputMode="numeric"
                      className={inputCls}
                      value={form.experience}
                      onChange={(e) => set("experience", e.target.value)}
                      placeholder="5"
                    />
                  </Field>
                </div>

                <Field label="ທັກສະ / ຄວາມຖະໜັດ" icon={FileText} required error={errors.skill}>
                  <textarea
                    rows={3}
                    className={`${inputCls} resize-none`}
                    value={form.skill}
                    onChange={(e) => set("skill", e.target.value)}
                    placeholder="ເຊັ່ນ: ຕິດຕັ້ງລະບົບໄຟຟ້າ, ແກ້ໄຂໄຟຟ້າລັດວົງຈອນ..."
                  />
                </Field>

                <div className="grid gap-5 sm:grid-cols-2">
                  <FileField
                    label="ປະຫວັດຫຍໍ້ (CV)"
                    icon={FileText}
                    accept="image/*"
                    file={files.cv}
                    hint="ຮູບພາບ (ບໍ່ບັງຄັບ)"
                    onChange={(f) => setFile("cv", f)}
                  />
                  <FileField
                    label="ໃບຢັ້ງຢືນວິຊາຊີບ"
                    icon={Award}
                    accept="image/*"
                    file={files.certificate}
                    hint="ຮູບພາບ (ບໍ່ບັງຄັບ)"
                    onChange={(f) => setFile("certificate", f)}
                  />
                </div>

                <MultiImageField
                  label="ຮູບຜົນງານ"
                  icon={ImagePlus}
                  files={files.portfolio}
                  max={MAX_PORTFOLIO}
                  error={errors.portfolio}
                  onAdd={(l) => addImages("portfolio", MAX_PORTFOLIO, l)}
                  onRemove={(i) => removeImage("portfolio", i)}
                />
              </Section>

              {/* ===== ເອກະສານ ===== */}
              <Section title="ເອກະສານຢັ້ງຢືນຕົວຕົນ">
                <div className="grid gap-5 sm:grid-cols-2">
                  <Field label="ປະເພດເອກະສານ" icon={IdCard} required>
                    <select
                      className={inputCls}
                      value={form.documentType}
                      onChange={(e) => set("documentType", e.target.value)}
                    >
                      {DOCUMENT_TYPES.map((d) => (
                        <option key={d.value} value={d.value}>
                          {d.label}
                        </option>
                      ))}
                    </select>
                  </Field>
                  <Field label="ເລກເອກະສານ" icon={IdCard} required error={errors.documentNo}>
                    <input
                      className={inputCls}
                      value={form.documentNo}
                      onChange={(e) => set("documentNo", e.target.value)}
                      placeholder="1234567890123"
                    />
                  </Field>
                  <Field label="ວັນອອກບັດ" icon={CalendarDays} required error={errors.issueDate}>
                    <input
                      type="date"
                      className={inputCls}
                      value={form.issueDate}
                      onChange={(e) => set("issueDate", e.target.value)}
                    />
                  </Field>
                  <Field label="ວັນໝົດອາຍຸ" icon={CalendarDays} required error={errors.expiryDate}>
                    <input
                      type="date"
                      className={inputCls}
                      value={form.expiryDate}
                      min={form.issueDate || undefined}
                      onChange={(e) => set("expiryDate", e.target.value)}
                    />
                  </Field>
                </div>

                {/* ຮູບເອກະສານ (documentImage) */}
                <MultiImageField
                  label="ຮູບເອກະສານ (ດ້ານໜ້າ / ດ້ານຫຼັງ)"
                  icon={IdCard}
                  files={files.documentImage}
                  max={MAX_DOCUMENT_IMAGE}
                  required
                  error={errors.documentImage}
                  onAdd={(l) => addImages("documentImage", MAX_DOCUMENT_IMAGE, l)}
                  onRemove={(i) => removeImage("documentImage", i)}
                />
              </Section>

              {/* ===== ຕິດຕໍ່ ===== */}
              <Section title="ຂໍ້ມູນຕິດຕໍ່">
                <div className="grid gap-5 sm:grid-cols-2">
                  <Field label="ເບີໂທລະສັບ" icon={Phone} required error={errors.tel}>
                    <input
                      type="tel"
                      inputMode="tel"
                      className={inputCls}
                      value={form.tel}
                      onChange={(e) => set("tel", e.target.value)}
                      placeholder="020 xxxx xxxx"
                    />
                  </Field>
                  <Field label="ອີເມວ" icon={Mail} required error={errors.email}>
                    <input
                      type="email"
                      inputMode="email"
                      className={inputCls}
                      value={form.email}
                      onChange={(e) => set("email", e.target.value)}
                      placeholder="mechanic@example.com"
                    />
                  </Field>
                </div>
              </Section>

              {/* ===== ຍອມຮັບ ===== */}
              <div>
                <label className="flex cursor-pointer items-start gap-3">
                  <input
                    type="checkbox"
                    checked={form.agree}
                    onChange={(e) => set("agree", e.target.checked)}
                    className="mt-1 h-5 w-5 shrink-0 accent-red-600"
                  />
                  <span className="text-sm text-gray-600">
                    ຂ້າພະເຈົ້າຢືນຢັນວ່າຂໍ້ມູນຖືກຕ້ອງ ແລະ ຍອມຮັບເງື່ອນໄຂການເປັນຊ່າງໃນລະບົບ
                  </span>
                </label>
                {errors.agree && (
                  <span className="mt-1 block text-sm text-red-600">{errors.agree}</span>
                )}
              </div>

              {Object.values(errors).some(Boolean) && (
                <p className="rounded-xl bg-red-50 px-4 py-3 text-sm text-red-600 ring-1 ring-red-100">
                  ກະລຸນາກວດສອບຂໍ້ມູນທີ່ມີຂໍ້ຄວາມສີແດງ ແລ້ວລອງສົ່ງອີກຄັ້ງ
                </p>
              )}
              {submitError && (
                <p className="rounded-xl bg-red-50 px-4 py-3 text-sm text-red-600 ring-1 ring-red-100">
                  {submitError}
                </p>
              )}
            </div>

            {/* ປຸ່ມລຸ່ມ */}
            <div className="flex shrink-0 flex-col-reverse gap-3 border-t border-indigo-50 bg-white px-6 py-4 sm:flex-row sm:justify-end">
              <button
                type="button"
                onClick={handleClose}
                disabled={loading}
                className="rounded-xl border border-indigo-100 px-6 py-3 font-semibold text-indigo-900 transition hover:bg-indigo-50 active:scale-95 disabled:opacity-50"
              >
                ຍົກເລີກ
              </button>
              <button
                type="submit"
                disabled={loading}
                className="inline-flex items-center justify-center gap-2 rounded-xl bg-red-600 px-8 py-3 font-semibold text-white shadow-lg shadow-red-600/25 transition hover:bg-red-700 active:scale-95 disabled:opacity-70"
              >
                {loading && <Loader2 className="h-5 w-5 animate-spin" />}
                {loading ? "ກຳລັງອັບໂຫຼດ ແລະ ສົ່ງ..." : "ສົ່ງໃບສະໝັກ"}
              </button>
            </div>
          </form>
        )}
      </div>
    </div>
  );
}