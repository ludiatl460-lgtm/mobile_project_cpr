// src/components/ProtectedRoute.tsx
"use client";

import { useEffect, useState } from "react";
import { usePathname, useRouter } from "next/navigation";

type Role = "ADMIN" | "CUSTOMER" | "MECHANIC";

interface ProtectedRouteProps {
  allowedRoles?: Role[];
  children: React.ReactNode;
}

// ຖອດລະຫັດ JWT (base64url) ແລ້ວກວດວ່າໝົດອາຍຸຫຼືຍັງ
const isTokenExpired = (token: string): boolean => {
  try {
    const base64 = token.split(".")[1].replace(/-/g, "+").replace(/_/g, "/");
    const payload = JSON.parse(atob(base64));
    if (!payload.exp) return false;
    return payload.exp * 1000 < Date.now();
  } catch {
    return true; // token ຜິດຮູບແບບ ຖືວ່າໃຊ້ບໍ່ໄດ້
  }
};

const clearAuth = () => {
  localStorage.removeItem("token");
  localStorage.removeItem("userId");
  localStorage.removeItem("role");
};

export default function ProtectedRoute({
  allowedRoles = ["ADMIN"],
  children,
}: ProtectedRouteProps) {
  const router = useRouter();
  const pathname = usePathname();
  const [authorized, setAuthorized] = useState(false);

  useEffect(() => {
    const token = localStorage.getItem("token");
    const role = localStorage.getItem("role") as Role | null;
    if (!token || !role || isTokenExpired(token)) {
      clearAuth();
      router.replace(`/login?redirect=${encodeURIComponent(pathname)}`);
      return;
    }
    if (!allowedRoles.includes(role)) {
      router.replace("/unauthorized");
      return;
    }
    setAuthorized(true);
  }, [pathname, router, allowedRoles]);

  if (!authorized) {
    return (
      <div className="flex min-h-screen items-center justify-center">
        ກຳລັງກວດສອບສິດທິ...
      </div>
    );
  }

  return <>{children}</>;
}