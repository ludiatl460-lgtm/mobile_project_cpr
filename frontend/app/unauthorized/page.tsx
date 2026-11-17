// src/app/unauthorized/page.tsx
"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";

export default function UnauthorizedPage() {
  const router = useRouter();

  const handleLogout = () => {
    localStorage.removeItem("token");
    localStorage.removeItem("userId");
    localStorage.removeItem("role");
    router.replace("/login");
  };

  return (
    <div className="flex min-h-screen items-center justify-center bg-gray-50 px-4">
      <div className="w-full max-w-md rounded-2xl bg-white p-8 text-center shadow-lg">
        <div className="mx-auto mb-4 flex h-16 w-16 items-center justify-center rounded-full bg-red-100">
          <svg
            xmlns="http://www.w3.org/2000/svg"
            className="h-8 w-8 text-red-600"
            fill="none"
            viewBox="0 0 24 24"
            stroke="currentColor"
            strokeWidth={2}
          >
            <path
              strokeLinecap="round"
              strokeLinejoin="round"
              d="M12 15v2m-6 4h12a2 2 0 002-2v-6a2 2 0 00-2-2H6a2 2 0 00-2 2v6a2 2 0 002 2zm10-10V7a4 4 0 00-8 0v4h8z"
            />
          </svg>
        </div>

        <h1 className="mb-2 text-2xl font-bold text-gray-800">
          ບໍ່ມີສິດເຂົ້າເຖິງ
        </h1>
        <p className="mb-6 text-gray-500">
          ຂໍອະໄພ, ບັນຊີຂອງທ່ານບໍ່ມີສິດທິເຂົ້າໃຊ້ໜ້ານີ້.
          ກະລຸນາຕິດຕໍ່ຜູ້ດູແລລະບົບ ຫຼື ເຂົ້າສູ່ລະບົບດ້ວຍບັນຊີອື່ນ.
        </p>

        <div className="flex flex-col gap-3 sm:flex-row sm:justify-center">
          <button
            onClick={() => router.back()}
            className="rounded-lg border border-gray-300 px-5 py-2 text-gray-700 transition hover:bg-gray-100"
          >
            ກັບຄືນ
          </button>
          <Link
            href="/"
            className="rounded-lg border border-gray-300 px-5 py-2 text-gray-700 transition hover:bg-gray-100"
          >
            ໜ້າຫຼັກ
          </Link>
          <button
            onClick={handleLogout}
            className="rounded-lg bg-red-600 px-5 py-2 text-white transition hover:bg-red-700"
          >
            ເຂົ້າສູ່ລະບົບໃໝ່
          </button>
        </div>
      </div>
    </div>
  );
}