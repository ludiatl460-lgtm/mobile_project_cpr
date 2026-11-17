"use client";
import { useState } from "react";
import { Eye, EyeOff, KeyRound, Lock, ShieldCheck, User } from "lucide-react";
import { kycMechanic } from "@/services/MechanicService";
import { useRouter } from "next/navigation";
export default function KycPage() {
  const [kycCode, setKycCode] = useState("");
  const [username, setUsername] = useState("");
  const [password, setPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [showConfirm, setShowConfirm] = useState(false);
  const [error, setError] = useState("");
  const [submitting, setSubmitting] = useState(false);
  const router = useRouter();
  const inputCls =
    "w-full rounded-lg border border-slate-300 py-2.5 pl-10 pr-10 text-slate-700 placeholder:text-slate-400 transition focus:border-red-600 focus:outline-none focus:ring-2 focus:ring-red-600/20";

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError("");

    if (!kycCode.trim() || !username.trim() || !password || !confirmPassword) {
      setError("ກະລຸນາປ້ອນຂໍ້ມູນໃຫ້ຄົບ");
      return;
    }
    if (password.length < 6) {
      setError("ລະຫັດຜ່ານຕ້ອງມີຢ່າງໜ້ອຍ 6 ຕົວອັກສອນ");
      return;
    }
    if (password !== confirmPassword) {
      setError("ລະຫັດຜ່ານ ແລະ ການຢືນຢັນລະຫັດຜ່ານບໍ່ກົງກັນ");
      return;
    }

    try {
      setSubmitting(true);
      await kycMechanic(kycCode.trim().toLowerCase(), username.trim(), password.trim());
      router.push("/")
      console.log({ kycCode: kycCode.trim(), username: username.trim(), password });
    } catch (err) {
      setError("ເກີດຂໍ້ຜິດພາດ ກະລຸນາລອງໃໝ່ອີກຄັ້ງ");
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <main className="flex min-h-screen items-center justify-center bg-slate-100 p-4">
      <div className="w-full max-w-md overflow-hidden rounded-2xl bg-white shadow-2xl">
        <div className="bg-indigo-950 px-6 py-7 text-center text-white">
          <div className="mx-auto mb-3 flex h-14 w-14 items-center justify-center rounded-full bg-white/20">
            <ShieldCheck size={30} />
          </div>
          <h1 className="text-xl font-bold">ຢືນຢັນຕົວຕົນ (KYC)</h1>
        </div>

        <form onSubmit={handleSubmit} className="space-y-4 p-6">
          <div>
            <label className="mb-1.5 block text-sm font-medium text-slate-700">ລະຫັດ KYC</label>
            <div className="relative">
              <KeyRound size={18} className="pointer-events-none absolute left-3 top-1/2 -translate-y-1/2 text-slate-400" />
              <input
                type="text"
                value={kycCode}
                onChange={(e) => setKycCode(e.target.value)}
                placeholder="ປ້ອນລະຫັດ KYC"
                className={inputCls}
              />
            </div>
          </div>

          <div>
            <label className="mb-1.5 block text-sm font-medium text-slate-700">ຊື່ຜູ້ໃຊ້</label>
            <div className="relative">
              <User size={18} className="pointer-events-none absolute left-3 top-1/2 -translate-y-1/2 text-slate-400" />
              <input
                type="text"
                value={username}
                onChange={(e) => setUsername(e.target.value)}
                autoComplete="username"
                placeholder="ປ້ອນຊື່ຜູ້ໃຊ້"
                className={inputCls}
              />
            </div>
          </div>

          <div>
            <label className="mb-1.5 block text-sm font-medium text-slate-700">ລະຫັດຜ່ານ</label>
            <div className="relative">
              <Lock size={18} className="pointer-events-none absolute left-3 top-1/2 -translate-y-1/2 text-slate-400" />
              <input
                type={showPassword ? "text" : "password"}
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                autoComplete="new-password"
                placeholder="ປ້ອນລະຫັດຜ່ານ"
                className={inputCls}
              />
              <button
                type="button"
                onClick={() => setShowPassword((v) => !v)}
                className="absolute right-3 top-1/2 -translate-y-1/2 text-slate-400 hover:text-slate-600"
              >
                {showPassword ? <EyeOff size={18} /> : <Eye size={18} />}
              </button>
            </div>
          </div>

          <div>
            <label className="mb-1.5 block text-sm font-medium text-slate-700">ຢືນຢັນລະຫັດຜ່ານ</label>
            <div className="relative">
              <Lock size={18} className="pointer-events-none absolute left-3 top-1/2 -translate-y-1/2 text-slate-400" />
              <input
                type={showConfirm ? "text" : "password"}
                value={confirmPassword}
                onChange={(e) => setConfirmPassword(e.target.value)}
                autoComplete="new-password"
                placeholder="ປ້ອນລະຫັດຜ່ານອີກຄັ້ງ"
                className={inputCls}
              />
              <button
                type="button"
                onClick={() => setShowConfirm((v) => !v)}
                className="absolute right-3 top-1/2 -translate-y-1/2 text-slate-400 hover:text-slate-600"
              >
                {showConfirm ? <EyeOff size={18} /> : <Eye size={18} />}
              </button>
            </div>
          </div>

          {error && (
            <p className="rounded-lg border border-red-200 bg-red-50 px-3 py-2 text-sm text-red-600">{error}</p>
          )}

          <button
            type="submit"
            disabled={submitting}
            className="w-full rounded-lg bg-indigo-950 py-2.5 font-medium text-white shadow transition hover:bg-indigo-900 disabled:cursor-not-allowed disabled:opacity-60"
          >
            {submitting ? "ກຳລັງສົ່ງ..." : "Submit"}
          </button>
        </form>
      </div>
    </main>
  );
}