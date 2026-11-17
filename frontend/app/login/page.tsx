"use client";

import { useState, type FormEvent } from "react";
import Link from "next/link";
import { Eye, EyeOff, Loader2 } from "lucide-react";
import { AuthLogin } from "@/auth/AuthLogin";
const LOGO_SRC = "/favicon.ico";

import { useRouter } from "next/navigation";
const inputCls =
  "w-full rounded-lg border border-red-300 bg-white px-4 py-3 text-indigo-950 placeholder:text-gray-400 outline-none transition focus:border-red-500 focus:ring-2 focus:ring-red-200";

export default function Login() {
  const [username, setUsername] = useState("");
  const [password, setPassword] = useState("");
  const [show, setShow] = useState(false);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState("");
  const router = useRouter()

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();
    setError("");

    if (!username.trim() || !password) {
      setError("ກະລຸນາປ້ອນຊື່ຜູ້ໃຊ້ ແລະ ລະຫັດຜ່ານໃຫ້ຄົບ");
      return;
    }

    setLoading(true);
    try {
      const result = await AuthLogin(username, password);
      if(result.user) {
        router.push("/dashboard")
      }
      await new Promise((r) => setTimeout(r, 800));
    } catch {
      setError("ກະລຸນາລອງໃໝ່ອີກຄັ້ງ");
    } finally {
      setLoading(false);
    }
  };

  return (
    <main className="flex min-h-screen w-full items-center justify-center bg-white px-4 py-10">
      <div className="w-full max-w-sm">

        <div className="mt-6 rounded-2xl border-2 shadow-2xl border-gray-300 bg-white p-6 sm:p-8">

         <div className="flex justify-center gap-4">
            <img
            src={LOGO_SRC}
            alt="HERO MAN"
            width={64}
            height={64}
            draggable={false}
            className="h-16 w-16 rounded-2xl object-contain shadow-sm ring-1 ring-gray-200"
          />
           <div className="">
               <h2 className="text-xl font-bold text-red-600">HERO MAN</h2>
               <p className="mt-1 text-sm text-gray-600">
                  ກະລຸນາປ້ອນຂໍ້ມູນເພື່ອເຂົ້າໃຊ້ງານ
               </p>
           </div>
         </div>
          <form onSubmit={handleSubmit} noValidate className="mt-6 space-y-4">
            {error && (
              <p
                role="alert"
                className="rounded-lg bg-red-50 px-3 py-2.5 text-sm text-red-600 ring-1 ring-red-100"
              >
                {error}
              </p>
            )}

            <label className="block">
              <span className="mb-1.5 block text-sm font-semibold text-indigo-950">
                ຊື່ຜູ້ໃຊ້
              </span>
              <input
                type="text"
                autoComplete="username"
                className={inputCls}
                value={username}
                onChange={(e) => {
                  setUsername(e.target.value);
                  setError("");
                }}
                placeholder="username"
              />
            </label>

            <label className="block">
              <span className="mb-1.5 block text-sm font-semibold text-indigo-950">
                ລະຫັດຜ່ານ
              </span>
              <div className="relative">
                <input
                  type={show ? "text" : "password"}
                  autoComplete="current-password"
                  className={`${inputCls} pr-12`}
                  value={password}
                  onChange={(e) => {
                    setPassword(e.target.value);
                    setError("");
                  }}
                  placeholder="••••••••"
                />
                <button
                  type="button"
                  onClick={() => setShow((v) => !v)}
                  aria-label={show ? "ເຊື່ອງລະຫັດຜ່ານ" : "ສະແດງລະຫັດຜ່ານ"}
                  className="absolute right-2 top-1/2 inline-flex h-9 w-9 -translate-y-1/2 items-center justify-center rounded-md text-gray-400 hover:text-indigo-900"
                >
                  {show ? (
                    <EyeOff className="h-5 w-5" />
                  ) : (
                    <Eye className="h-5 w-5" />
                  )}
                </button>
              </div>
            </label>

            <button
              type="submit"
              disabled={loading}
              className="inline-flex w-full items-center justify-center gap-2 rounded-lg bg-indigo-950 px-6 py-3 font-semibold text-white transition hover:bg-indigo-900 active:scale-[0.98] disabled:opacity-70"
            >
              {loading && <Loader2 className="h-5 w-5 animate-spin" />}
              {loading ? "ກຳລັງເຂົ້າສູ່ລະບົບ..." : "ເຂົ້າສູ່ລະບົບ"}
            </button>
          </form>
        </div>

        <Link
          href="/"
          className="mt-5 block text-center text-sm font-semibold text-red-600 transition hover:text-red-700"
        >
          ← ກັບໜ້າຫຼັກ
        </Link>
      </div>
    </main>
  );
}