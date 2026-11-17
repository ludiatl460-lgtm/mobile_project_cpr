"use client";

import { useEffect, useState, type CSSProperties } from "react";
import {
  ShieldCheck,
  Zap,
  BadgeCheck,
  Headset,
  type LucideIcon,
} from "lucide-react";

// ຂະໜາດຮູບຕົ້ນສະບັບ: 1672 x 941 px (16:9)
const images = [
  "/images/hero/img1.png",
  "/images/hero/img2.png",
  "/images/hero/img3.png",
  "/images/hero/img4.png",
  "/images/hero/img5.png",
  "/images/hero/img6.png",
  "/images/hero/img7.png",
];

type Card = {
  title: string;
  desc: string;
  icon: LucideIcon;
  accent: string;
  soft: string;
  hover: string;
  iconColor: string;
};

const cards: Card[] = [
  {
    title: "ຄວາມປອດໄພ",
    desc: "ລະບົບຂອງພວກເຮົາມີການຈົດທະບຽນໄວ້ຢ່າງຖືກຕ້ອງຕາມລະບຽບກົດໝາຍ, ຈ່າຍຜ່ານລະບົບເທົ່ານັ້ນ ເງິນຂອງທ່ານຈະບໍ່ຫາຍຖ້າເຮົາແກ້ໄຂບັນຫາຂອງທ່ານບໍ່ສຳເລັດ ແລະ ຊ່າງໃນລະບົບເຮົາຖືກກວດສອບຄວາມຖືກຕ້ອງຂອງຂໍ້ມູນຮຽບຮ້ອຍແລ້ວ",
    icon: ShieldCheck,
    accent: "before:bg-emerald-500",
    soft: "bg-emerald-50",
    hover: "group-hover:bg-emerald-600",
    iconColor: "text-emerald-600",
  },
  {
    title: "ຄວາມວ່ອງໄວ",
    desc: "ແຈ້ງບັນຫາຜ່ານລະບົບໄດ້ທຸກເວລາ ແລະ ຈັບຄູ່ກັບຊ່າງທີ່ຢູ່ໃກ້ທ່ານທີ່ສຸດ ເພື່ອໃຫ້ຊ່າງເຂົ້າເຖິງໄດ້ໄວ ປະຢັດເວລາໃນການຄົ້ນຫາ ແລະ ໂທຫາຊ່າງດ້ວຍຕົນເອງ",
    icon: Zap,
    accent: "before:bg-amber-500",
    soft: "bg-amber-50",
    hover: "group-hover:bg-amber-500",
    iconColor: "text-amber-600",
  },
  {
    title: "ຮັບປະກັນ",
    desc: "ທຸກງານບໍລິການມີການຮັບປະກັນຜົນງານ ຖ້າພົບບັນຫາຫຼັງການສ້ອມແປງ ທ່ານສາມາດແຈ້ງກັບມາໄດ້ ແລະ ທີມງານຈະປະສານໃຫ້ຊ່າງກັບມາແກ້ໄຂໃຫ້ໂດຍບໍ່ຕ້ອງເສຍຄ່າໃຊ້ຈ່າຍເພີ່ມ",
    icon: BadgeCheck,
    accent: "before:bg-indigo-500",
    soft: "bg-indigo-50",
    hover: "group-hover:bg-indigo-600",
    iconColor: "text-indigo-600",
  },
  {
    title: "ບໍລິການ",
    desc: "ມີທີມງານຄອຍຊ່ວຍເຫຼືອ ແລະ ໃຫ້ຄຳປຶກສາຕະຫຼອດການໃຊ້ງານ ລາຄາໂປ່ງໃສ ເຫັນຄ່າບໍລິການກ່ອນຕົກລົງ ບໍ່ມີຄ່າໃຊ້ຈ່າຍແອບແຝງ",
    icon: Headset,
    accent: "before:bg-rose-500",
    soft: "bg-rose-50",
    hover: "group-hover:bg-rose-500",
    iconColor: "text-rose-600",
  },
];

const INTERVAL = 3500; // ເວລາຄ້າງຕໍ່ຮູບ (ms)
const DURATION = 900; // ເວລາເລື່ອນ (ms)
const GAP = 3; // ໄລຍະຫ່າງລະຫວ່າງຮູບ (% ຂອງຄວາມກວ້າງຮູບກາງ)

/* ================= ພື້ນຫຼັງຈັກກະວານ ================= */

const spaceCss = `
@keyframes sp-twinkle {
  0%, 100% { opacity: 0.25; transform: scale(0.8); }
  50% { opacity: 1; transform: scale(1.15); }
}
@keyframes sp-orbit {
  to { transform: translate(-50%, -50%) rotate(360deg); }
}
@keyframes sp-aurora {
  0%, 100% { transform: translateX(-8%) skewX(-12deg); opacity: 0.35; }
  50% { transform: translateX(8%) skewX(-12deg); opacity: 0.6; }
}
@keyframes sp-sweep {
  0% { transform: translateX(-120%); }
  100% { transform: translateX(300%); }
}
.sp-star {
  position: absolute;
  border-radius: 9999px;
  background: #fff;
  animation: sp-twinkle var(--d, 3s) ease-in-out infinite;
  animation-delay: var(--delay, 0s);
}
.sp-orbit {
  position: absolute;
  left: 50%;
  top: 50%;
  border-radius: 9999px;
  border: 1px solid rgba(255, 255, 255, 0.08);
  transform: translate(-50%, -50%);
  animation: sp-orbit var(--spin, 60s) linear infinite;
}
.sp-orbit::after {
  content: "";
  position: absolute;
  top: -5px;
  left: 50%;
  height: 10px;
  width: 10px;
  margin-left: -5px;
  border-radius: 9999px;
  background: #f87171;
  box-shadow: 0 0 14px 4px rgba(248, 113, 113, 0.7);
}
.sp-aurora {
  position: absolute;
  left: -10%;
  width: 120%;
  height: 40%;
  filter: blur(40px);
  animation: sp-aurora 9s ease-in-out infinite;
}
.sp-line {
  position: absolute;
  left: 0;
  height: 1px;
  width: 40%;
  background: linear-gradient(90deg, transparent, rgba(165,180,252,0.8), transparent);
  animation: sp-sweep 7s linear infinite;
  animation-delay: var(--delay, 0s);
}
@media (prefers-reduced-motion: reduce) {
  .sp-star, .sp-orbit, .sp-aurora, .sp-line { animation: none; }
}
`;

// ຄ່າດາວຄົງທີ່ (ບໍ່ໃຊ້ random ເພື່ອກັນ hydration mismatch)
const stars = Array.from({ length: 70 }, (_, i) => {
  const r = (n: number) => ((i * n * 9301 + 49297) % 233280) / 233280;
  return {
    top: `${r(7) * 100}%`,
    left: `${r(13) * 100}%`,
    size: r(3) > 0.85 ? 3 : r(5) > 0.5 ? 2 : 1,
    d: `${2 + r(11) * 4}s`,
    delay: `${r(17) * 5}s`,
  };
});

const cssVar = (vars: Record<string, string>) => vars as CSSProperties;

function SpaceBackground() {
  return (
    <div
      className="pointer-events-none absolute inset-0 overflow-hidden"
      aria-hidden="true"
    >
      <style>{spaceCss}</style>

      {/* Aurora */}
      <div className="sp-aurora top-[8%] bg-gradient-to-r from-indigo-500/0 via-indigo-400/40 to-fuchsia-500/0" />
      <div
        className="sp-aurora top-[55%] bg-gradient-to-r from-red-500/0 via-red-500/25 to-indigo-500/0"
        style={{ animationDelay: "-4s" }}
      />

      {/* ວົງໂຄຈອນ + ດາວເຄາະເຄື່ອນທີ່ */}
      <div className="sp-orbit h-[420px] w-[420px]" style={cssVar({ "--spin": "50s" })} />
      <div className="sp-orbit h-[720px] w-[720px]" style={cssVar({ "--spin": "80s" })} />
      <div className="sp-orbit h-[1040px] w-[1040px]" style={cssVar({ "--spin": "120s" })} />

      {/* ເສັ້ນແສງແລ່ນ */}
      <div className="sp-line top-[22%]" style={cssVar({ "--delay": "0s" })} />
      <div className="sp-line top-[48%]" style={cssVar({ "--delay": "-2.5s" })} />
      <div className="sp-line top-[78%]" style={cssVar({ "--delay": "-5s" })} />

      {/* ດາວກະພິບ */}
      {stars.map((s, i) => (
        <span
          key={i}
          className="sp-star"
          style={{
            top: s.top,
            left: s.left,
            width: s.size,
            height: s.size,
            ...cssVar({ "--d": s.d, "--delay": s.delay }),
          }}
        />
      ))}
    </div>
  );
}

/* ================= Home Section ================= */

export default function HomeSection() {
  const total = images.length;
  const [index, setIndex] = useState(0);

  // ເລື່ອນອັດຕະໂນມັດຢ່າງດຽວ
  useEffect(() => {
    const timer = setInterval(() => {
      setIndex((i) => (i + 1) % total);
    }, INTERVAL);
    return () => clearInterval(timer);
  }, [total]);

  // ໄລຍະຫ່າງແບບວົນ: -3 ... 0 ... +3 (0 = ຮູບກາງ)
  const getOffset = (i: number) => {
    let d = i - index;
    const half = total / 2;
    if (d > half) d -= total;
    if (d < -half) d += total;
    return d;
  };

  return (
    <div id="home" className="scroll-mt-16">
      {/* ===== Carousel (ເລື່ອນເອງ + ພື້ນຫຼັງຈັກກະວານ) ===== */}
      <section
        className="
          relative w-full select-none overflow-hidden bg-gradient-to-b from-indigo-950 via-indigo-900 to-indigo-950
          py-6 sm:py-8
          md:flex md:h-[66svh] md:flex-col md:justify-center md:py-0
        "
      >
        <SpaceBackground />

        {/* ແສງພື້ນຫຼັງ */}
        <div className="pointer-events-none absolute left-1/2 top-1/2 h-72 w-72 -translate-x-1/2 -translate-y-1/2 rounded-full bg-red-600/20 blur-3xl" />

        {/* ເວທີ:
            - ມືຖື: ກວ້າງ 78% ແລ້ວຄວາມສູງຕາມ 16:9
            - md ຂຶ້ນໄປ: ຄວາມສູງ = 82% ຂອງ section (2/3 ຂອງຈໍ), ຄວາມກວ້າງຕາມ 16:9 */}
        <div
          className="
            pointer-events-none relative mx-auto aspect-[16/9] w-[78%]
            md:h-[82%] md:w-auto
          "
        >
          {images.map((src, i) => {
            const offset = getOffset(i);
            const abs = Math.abs(offset);
            const visible = abs <= 2; // ສະແດງສູງສຸດ 2 ຮູບແຕ່ລະຂ້າງ

            const scale = abs === 0 ? 1 : abs === 1 ? 0.8 : 0.62;
            const opacity = abs === 0 ? 1 : abs === 1 ? 0.55 : 0;
            const x = offset * (100 * 0.78 + GAP);

            return (
              <div
                key={src}
                className="absolute inset-0 overflow-hidden rounded-2xl shadow-2xl ring-1 ring-white/10"
                style={{
                  transform: `translateX(${x}%) scale(${scale})`,
                  opacity: visible ? opacity : 0,
                  zIndex: 10 - abs,
                  transition: `transform ${DURATION}ms cubic-bezier(0.65, 0, 0.35, 1), opacity ${DURATION}ms ease`,
                  willChange: "transform, opacity",
                }}
              >
                {/* eslint-disable-next-line @next/next/no-img-element */}
                <img
                  src={src}
                  alt={`ແບນເນີ ${i + 1}`}
                  draggable={false}
                  className="h-full w-full object-cover object-center"
                />
                {/* ເງົາປົກຮູບທີ່ບໍ່ໄດ້ໂຟກັສ */}
                <div
                  className="absolute inset-0 bg-indigo-950 transition-opacity"
                  style={{
                    opacity: abs === 0 ? 0 : 0.35,
                    transitionDuration: `${DURATION}ms`,
                  }}
                />
              </div>
            );
          })}
        </div>
      </section>

      {/* ===== Cards ===== */}
      <div className="bg-gradient-to-b from-gray-50 to-white">
        <div className="container mx-auto px-6 py-10 lg:px-10 lg:py-16">
          <div className="grid grid-cols-1 gap-5 md:grid-cols-2 md:gap-6 lg:grid-cols-4">
            {cards.map((card, i) => {
              const Icon = card.icon;
              return (
                <div
                  key={card.title}
                  className={`
                    group relative overflow-hidden rounded-2xl border-2 border-gray-200/80
                    bg-white p-6 shadow-2xl ring-1 ring-black/[0.02]
                    transition-all duration-300
                    hover:-translate-y-1.5 hover:shadow-xl hover:shadow-indigo-950/10
                    before:absolute before:inset-x-0 before:top-0 before:h-1
                    before:origin-left before:scale-x-0 before:transition-transform before:duration-300
                    hover:before:scale-x-100
                    ${card.accent}
                  `}
                >
                  <span className="absolute right-5 top-4 select-none text-5xl font-bold text-gray-100 transition-colors duration-300 group-hover:text-gray-200/80">
                    {String(i + 1).padStart(2, "0")}
                  </span>

                  <div
                    className={`
                      relative flex h-14 w-14 items-center justify-center rounded-2xl
                      transition-colors duration-300
                      ${card.soft} ${card.hover}
                    `}
                  >
                    <Icon
                      className={`h-7 w-7 transition-colors duration-300 group-hover:text-white ${card.iconColor}`}
                      strokeWidth={2}
                    />
                  </div>

                  <h2 className="relative mt-5 text-xl font-semibold text-indigo-950">
                    {card.title}
                  </h2>
                  <p className="relative mt-2.5 text-[15px] leading-relaxed text-gray-600">
                    {card.desc}
                  </p>
                </div>
              );
            })}
          </div>
        </div>
      </div>
    </div>
  );
}