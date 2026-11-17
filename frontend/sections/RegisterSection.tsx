"use client";

import { useState } from "react";
import {
  CheckCircle2,
  ClipboardList,
  UserCheck,
  ShieldCheck,
  Wrench,
  Wallet,
  CalendarClock,
  TrendingUp,
  ArrowRight,
  type LucideIcon,
} from "lucide-react";
import RegisterFormModal from "@/components/FormRegister";

const requirements = [
  "ອາຍຸ 18 ປີຂຶ້ນໄປ",
  "ມີບັດປະຈຳຕົວ ຫຼື ໜັງສືຜ່ານແດນທີ່ຍັງບໍ່ໝົດອາຍຸ",
  "ມີທັກສະ ແລະ ປະສົບການດ້ານຊ່າງຢ່າງໜ້ອຍ 1 ປີ",
  "ມີໂທລະສັບສະມາດໂຟນ ແລະ ເບີໂທທີ່ຕິດຕໍ່ໄດ້",
  "ມີອຸປະກອນເຄື່ອງມືຊ່າງເປັນຂອງຕົນເອງ",
  "ມີຄວາມຊື່ສັດ ສຸພາບ ແລະ ຮັບຜິດຊອບຕໍ່ງານ",
  "ຍອມຮັບການກວດສອບຂໍ້ມູນຈາກທີມງານ",
];

const steps: { icon: LucideIcon; title: string; desc: string }[] = [
  { icon: ClipboardList, title: "ສະໝັກ", desc: "ກອກຟອມສະໝັກອອນລາຍໃນບໍ່ເທົ່າໃດນາທີ" },
  { icon: ShieldCheck, title: "ກວດສອບ", desc: "ທີມງານກວດສອບຂໍ້ມູນ ແລະ ຄວາມຊຳນານ" },
  { icon: UserCheck, title: "ອະນຸມັດ", desc: "ແຈ້ງຜົນ ແລະ ເປີດບັນຊີຊ່າງໃນລະບົບ" },
  { icon: Wrench, title: "ເລີ່ມຮັບງານ", desc: "ຮັບງານຈາກລູກຄ້າທີ່ຢູ່ໃກ້ທ່ານ" },
];

const benefits: { icon: LucideIcon; title: string; desc: string }[] = [
  { icon: Wallet, title: "ລາຍຮັບດີ", desc: "ໄດ້ຮັບຄ່າບໍລິການຜ່ານລະບົບຢ່າງໂປ່ງໃສ" },
  { icon: CalendarClock, title: "ເລືອກເວລາເອງ", desc: "ຮັບງານໄດ້ຕາມເວລາທີ່ທ່ານສະດວກ" },
  { icon: TrendingUp, title: "ມີງານສະໝ່ຳສະເໝີ", desc: "ລູກຄ້າຈັບຄູ່ໃຫ້ອັດຕະໂນມັດ ບໍ່ຕ້ອງຫາເອງ" },
];

export default function RegisterSection() {
  const [open, setOpen] = useState(false);

  return (
    <section
      id="register"
      className="relative scroll-mt-16 overflow-hidden bg-gradient-to-b from-white via-indigo-50/40 to-white"
    >
      <div className="pointer-events-none absolute -left-32 top-0 h-80 w-80 rounded-full bg-indigo-100/60 blur-3xl" />
      <div className="pointer-events-none absolute -right-32 bottom-0 h-80 w-80 rounded-full bg-red-100/50 blur-3xl" />

      <div className="container relative mx-auto px-6 py-16 lg:px-10 lg:py-24">
        {/* ຫົວຂໍ້ */}
        <div className="mx-auto max-w-2xl text-center">
          <span className="inline-flex items-center rounded-full bg-red-50 px-4 py-1.5 text-sm font-semibold text-red-600 ring-1 ring-red-100">
            ເງື່ອນໄຂ ແລະ ການສະໝັກ
          </span>
          <h2 className="mt-5 text-3xl font-bold leading-tight text-indigo-950 sm:text-4xl">
            ຮ່ວມເປັນຊ່າງກັບພວກເຮົາ
            <span className="text-red-600"> ສ້າງລາຍຮັບທີ່ໝັ້ນຄົງ</span>
          </h2>
          <p className="mt-4 text-base leading-relaxed text-gray-600 sm:text-lg">
            ຖ້າທ່ານມີທັກສະດ້ານຊ່າງ ແລະ ຢາກມີລູກຄ້າສະໝ່ຳສະເໝີ ສະໝັກເປັນຊ່າງໃນລະບົບຂອງພວກເຮົາໄດ້ເລີຍ
          </p>
        </div>

        {/* ຂັ້ນຕອນ */}
        <div className="mt-12 grid grid-cols-1 gap-5 sm:grid-cols-2 lg:grid-cols-4">
          {steps.map(({ icon: Icon, title, desc }, i) => (
            <div
              key={title}
              className="group relative rounded-2xl border border-indigo-100 bg-white p-6 text-center shadow-sm transition-all duration-300 hover:-translate-y-1.5 hover:border-red-200 hover:shadow-xl hover:shadow-indigo-950/10"
            >
              <span className="absolute left-4 top-3 select-none text-4xl font-bold text-indigo-50 transition-colors group-hover:text-red-50">
                {i + 1}
              </span>
              <div className="relative mx-auto flex h-14 w-14 items-center justify-center rounded-2xl bg-indigo-950 text-white transition-colors duration-300 group-hover:bg-red-600">
                <Icon className="h-7 w-7" />
              </div>
              <h3 className="relative mt-4 text-lg font-semibold text-indigo-950">{title}</h3>
              <p className="relative mt-1.5 text-sm leading-relaxed text-gray-600">{desc}</p>
            </div>
          ))}
        </div>

        {/* ເງື່ອນໄຂ + ສິດທິປະໂຫຍດ */}
        <div className="mt-12 grid gap-6 lg:grid-cols-2 lg:gap-8">
          <div className="rounded-3xl border border-indigo-100 bg-white p-6 shadow-sm sm:p-8">
            <h3 className="text-xl font-bold text-indigo-950 sm:text-2xl">ເງື່ອນໄຂຜູ້ສະໝັກ</h3>
            <ul className="mt-5 space-y-3.5">
              {requirements.map((text) => (
                <li key={text} className="flex items-start gap-3">
                  <CheckCircle2 className="mt-0.5 h-6 w-6 shrink-0 text-red-600" />
                  <span className="text-indigo-900">{text}</span>
                </li>
              ))}
            </ul>
          </div>

          <div className="relative overflow-hidden rounded-3xl bg-indigo-950 p-6 text-white shadow-xl shadow-indigo-950/20 sm:p-8">
            <div className="pointer-events-none absolute -right-16 -top-16 h-56 w-56 rounded-full bg-red-600/30 blur-3xl" />
            <h3 className="relative text-xl font-bold sm:text-2xl">ສິດທິປະໂຫຍດຂອງຊ່າງ</h3>
            <ul className="relative mt-5 space-y-5">
              {benefits.map(({ icon: Icon, title, desc }) => (
                <li key={title} className="flex items-start gap-4">
                  <div className="flex h-12 w-12 shrink-0 items-center justify-center rounded-xl bg-white/10 ring-1 ring-white/15">
                    <Icon className="h-6 w-6 text-red-400" />
                  </div>
                  <div>
                    <p className="font-semibold">{title}</p>
                    <p className="mt-0.5 text-sm text-indigo-100/80">{desc}</p>
                  </div>
                </li>
              ))}
            </ul>

            <button
              onClick={() => setOpen(true)}
              className="group relative mt-8 inline-flex w-full items-center justify-center gap-2 rounded-xl bg-red-600 px-6 py-3.5 font-semibold text-white shadow-lg shadow-red-900/40 transition hover:bg-red-500 active:scale-95"
            >
              ສະໝັກເປັນຊ່າງເລີຍ
              <ArrowRight className="h-5 w-5 transition-transform group-hover:translate-x-1" />
            </button>
          </div>
        </div>
      </div>

      {/* Popup ຟອມ (ແຍກເປັນ component ຕ່າງຫາກ) */}
      <RegisterFormModal open={open} onClose={() => setOpen(false)} />
    </section>
  );
}