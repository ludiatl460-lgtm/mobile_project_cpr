"use client";
import Link from "next/link";

const quickLinks = [
  { name: "ໜ້າຫຼັກ", href: "#home" },
  { name: "ກ່ຽວກັບເຮົາ", href: "#about" },
  { name: "ເງື່ອນໄຂ ແລະ ການສະໝັກ", href: "#register" },
  { name: "ດາວໂຫລດແອັບ", href: "#download" },
];

const contacts = [
  {
    label: "ໂທລະສັບ",
    value: "020 0000 0000", // ແກ້ເປັນເບີຈິງ
    href: "tel:+8562000000000",
    icon: (
      <path d="M5 4h4l2 5-2.5 1.5a11 11 0 0 0 5 5L15 13l5 2v4a2 2 0 0 1-2 2A16 16 0 0 1 3 6a2 2 0 0 1 2-2z" />
    ),
  },
  {
    label: "ອີເມວ",
    value: "contact@heroman.la", // ແກ້ເປັນອີເມວຈິງ
    href: "mailto:contact@heroman.la",
    icon: (
      <>
        <rect x="3" y="5" width="18" height="14" rx="2" />
        <path d="M3 7l9 6 9-6" />
      </>
    ),
  },
  {
    label: "ທີ່ຢູ່",
    value: "ນະຄອນຫຼວງວຽງຈັນ, ສປປ ລາວ", // ແກ້ເປັນທີ່ຢູ່ຈິງ
    href: "",
    icon: (
      <>
        <path d="M12 21s7-6.2 7-11a7 7 0 1 0-14 0c0 4.8 7 11 7 11z" />
        <circle cx="12" cy="10" r="2.5" />
      </>
    ),
  },
];

const hours = [
  { day: "ຈັນ - ສຸກ", time: "08:00 - 17:00" }, // ແກ້ເປັນເວລາຈິງ
  { day: "ເສົາ", time: "08:00 - 12:00" },
  { day: "ອາທິດ", time: "ປິດ" },
];

const socials = [
  {
    name: "Facebook",
    href: "https://facebook.com", // ແກ້ເປັນລິ້ງຈິງ
    path: "M14 8h3V4h-3a4 4 0 0 0-4 4v2H7v4h3v6h4v-6h3l1-4h-4V8z",
  },
  {
    name: "WhatsApp",
    href: "https://wa.me/8562000000000", // ແກ້ເປັນເບີຈິງ
    path: "M4 20l1.3-4.2A8 8 0 1 1 8.4 18.8L4 20zm5-11c0 3 3 6 6 6l1-1.5-2-1-1 .8c-1-.4-2-1.4-2.4-2.4l.8-1-1-2L9 9z",
  },
  {
    name: "TikTok",
    href: "https://tiktok.com", // ແກ້ເປັນລິ້ງຈິງ
    path: "M14 4v10.5a3 3 0 1 1-3-3M14 4c.3 2.3 1.8 3.8 4 4",
  },
];

const stores = [
  {
    name: "Google Play",
    hint: "ດາວໂຫລດໄດ້ທີ່",
    href: "#", // ແກ້ເປັນລິ້ງ Play Store
    path: "M5 3l14 9-14 9V3z",
  },
  {
    name: "App Store",
    hint: "ດາວໂຫລດໄດ້ທີ່",
    href: "#", // ແກ້ເປັນລິ້ງ App Store
    path: "M12 7c1.5-2 4-2 5-1-2 1-2 4 0 5-1 3-3 6-5 6-1 0-1.5-.5-3-.5S7 18 6 17c-2-3-2-8 1-9.5 1.5-.8 3 0 5-.5z",
  },
];

function Icon({
  children,
  className = "h-4 w-4",
}: {
  children: React.ReactNode;
  className?: string;
}) {
  return (
    <svg
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
      strokeLinecap="round"
      strokeLinejoin="round"
      className={className}
      aria-hidden="true"
    >
      {children}
    </svg>
  );
}

function Heading({ children }: { children: React.ReactNode }) {
  return (
    <h3 className="mb-4 border-l-4 border-red-600 pl-3 text-[16px] font-bold text-white">
      {children}
    </h3>
  );
}

export default function FooterSection() {
  const scrollTo = (e: React.MouseEvent, href: string) => {
    if (!href.startsWith("#") || href === "#") return;
    e.preventDefault();
    document
      .getElementById(href.slice(1))
      ?.scrollIntoView({ behavior: "smooth", block: "start" });
  };

  const toTop = () => window.scrollTo({ top: 0, behavior: "smooth" });

  return (
    <footer
      id="footer"
      className="relative flex min-h-[70vh] flex-col border-t-4 border-red-600 bg-indigo-950 text-indigo-100"
    >
      {/* ແຖບຊວນສະໝັກ */}
      <div className="border-b border-indigo-900 bg-indigo-900/40">
        <div className="container mx-auto flex flex-col items-center justify-between gap-4 px-4 py-8 text-center md:flex-row md:px-5 md:text-left">
          <div>
            <p className="text-[20px] font-bold text-white md:text-[24px]">
              ພ້ອມເປັນສ່ວນໜຶ່ງຂອງ HERO MAN ແລ້ວບໍ?
            </p>
            <p className="mt-1 text-indigo-200/80">
              ສະໝັກງ່າຍໆ ພຽງບໍ່ເທົ່າໃດບາດກ້າວ ແລ້ວເລີ່ມໃຊ້ງານໄດ້ທັນທີ.
            </p>
          </div>
          <div className="flex flex-wrap justify-center gap-3">
            <a
              href="#register"
              onClick={(e) => scrollTo(e, "#register")}
              className="rounded-lg bg-red-600 px-6 py-3 font-bold text-white shadow-lg transition duration-150 hover:bg-red-500 active:scale-95"
            >
              ສະໝັກດຽວນີ້
            </a>
            <a
              href="#download"
              onClick={(e) => scrollTo(e, "#download")}
              className="rounded-lg border border-indigo-700 px-6 py-3 font-bold text-white transition duration-150 hover:bg-indigo-900 active:scale-95"
            >
              ດາວໂຫລດແອັບ
            </a>
          </div>
        </div>
      </div>

      {/* ເນື້ອຫາຫຼັກ */}
      <div className="flex flex-1 items-center">
        <div className="container mx-auto grid gap-10 px-4 py-12 sm:grid-cols-2 md:px-5 lg:grid-cols-4">
          {/* ແບຣນ */}
          <div>
            <h2 className="text-[24px] font-bold tracking-wide text-red-500">
              HERO MAN
            </h2>
            <p className="mt-3 max-w-sm leading-relaxed text-indigo-200/80">
              ບໍລິການທີ່ໃກ້ຕົວທ່ານ ສະໝັກງ່າຍ ໃຊ້ງ່າຍ ຜ່ານແອັບດຽວ.
              ພວກເຮົາພ້ອມດູແລທຸກຄວາມຕ້ອງການຂອງທ່ານ ດ້ວຍທີມງານທີ່ເຊື່ອຖືໄດ້.
            </p>

            <p className="mb-2 mt-6 text-[13px] text-indigo-300/70">
              ຕິດຕາມພວກເຮົາ
            </p>
            <div className="flex gap-2">
              {socials.map((s) => (
                <a
                  key={s.name}
                  href={s.href}
                  target="_blank"
                  rel="noopener noreferrer"
                  aria-label={s.name}
                  className="inline-flex h-10 w-10 items-center justify-center rounded-lg bg-indigo-900 text-indigo-100 transition duration-150 hover:bg-red-600 hover:text-white active:scale-90"
                >
                  <Icon className="h-5 w-5">
                    <path d={s.path} />
                  </Icon>
                </a>
              ))}
            </div>
          </div>

          {/* ເມນູລັດ */}
          <div>
            <Heading>ເມນູລັດ</Heading>
            <ul className="space-y-1">
              {quickLinks.map((l) => (
                <li key={l.href}>
                  <a
                    href={l.href}
                    onClick={(e) => scrollTo(e, l.href)}
                    className="inline-block rounded-lg py-1.5 text-indigo-200/80 transition duration-150 hover:translate-x-1 hover:text-red-400"
                  >
                    {l.name}
                  </a>
                </li>
              ))}
            </ul>
          </div>

          {/* ຂໍ້ມູນຕິດຕໍ່ */}
          <div>
            <Heading>ຂໍ້ມູນຕິດຕໍ່</Heading>
            <ul className="space-y-3">
              {contacts.map((c) => {
                const body = (
                  <>
                    <span className="mt-0.5 inline-flex h-9 w-9 shrink-0 items-center justify-center rounded-lg bg-indigo-900 text-red-400">
                      <Icon>{c.icon}</Icon>
                    </span>
                    <span>
                      <span className="block text-[13px] text-indigo-300/70">
                        {c.label}
                      </span>
                      <span className="block break-all text-indigo-50">
                        {c.value}
                      </span>
                    </span>
                  </>
                );
                return (
                  <li key={c.label}>
                    {c.href ? (
                      <a
                        href={c.href}
                        className="flex items-start gap-3 transition hover:text-red-400"
                      >
                        {body}
                      </a>
                    ) : (
                      <div className="flex items-start gap-3">{body}</div>
                    )}
                  </li>
                );
              })}
            </ul>
          </div>

          {/* ເວລາເຮັດວຽກ + ແອັບ */}
          <div>
            <Heading>ເວລາເຮັດວຽກ</Heading>
            <ul className="space-y-2">
              {hours.map((h) => (
                <li
                  key={h.day}
                  className="flex items-center justify-between gap-3 border-b border-indigo-900 pb-2 text-[14px]"
                >
                  <span className="flex items-center gap-2 text-indigo-200/80">
                    <Icon className="h-4 w-4 text-red-400">
                      <circle cx="12" cy="12" r="9" />
                      <path d="M12 7v5l3 2" />
                    </Icon>
                    {h.day}
                  </span>
                  <span className="font-bold text-indigo-50">{h.time}</span>
                </li>
              ))}
            </ul>

            <p className="mb-2 mt-6 text-[13px] text-indigo-300/70">
              ດາວໂຫລດແອັບ
            </p>
            <div className="flex flex-col gap-2">
              {stores.map((s) => (
                <a
                  key={s.name}
                  href={s.href}
                  onClick={(e) => scrollTo(e, s.href)}
                  className="flex items-center gap-3 rounded-lg bg-indigo-900 px-3 py-2 transition duration-150 hover:bg-red-600 active:scale-95"
                >
                  <Icon className="h-6 w-6 text-white">
                    <path d={s.path} />
                  </Icon>
                  <span className="leading-tight">
                    <span className="block text-[11px] text-indigo-200/80">
                      {s.hint}
                    </span>
                    <span className="block font-bold text-white">{s.name}</span>
                  </span>
                </a>
              ))}
            </div>
          </div>
        </div>
      </div>

      {/* ແຖບລຸ່ມສຸດ */}
      <div className="border-t border-indigo-900">
        <div className="container mx-auto flex flex-col items-center justify-between gap-3 px-4 py-4 text-[13px] text-indigo-300/70 md:flex-row md:px-5">
          <p>© 01/11/2026 HERO MAN. ສະຫງວນລິຂະສິດ.</p>

          <div className="flex flex-wrap items-center justify-center gap-x-5 gap-y-1">
            <Link href="/privacy" className="transition hover:text-red-400">
              ນະໂຍບາຍຄວາມເປັນສ່ວນຕົວ
            </Link>
            <Link href="/terms" className="transition hover:text-red-400">
              ຂໍ້ກຳນົດການໃຊ້ງານ
            </Link>
            <Link
              href="/login"
              className="transition hover:text-red-400"
            >
              ເຂົ້າສູ່ລະບົບແອັດມິນ
            </Link>
            <button
              onClick={toTop}
              aria-label="ກັບຂຶ້ນດ້ານເທິງ"
              className="inline-flex h-9 w-9 items-center justify-center rounded-lg bg-red-600 text-white transition duration-150 hover:bg-red-500 active:scale-90"
            >
              <Icon className="h-4 w-4">
                <path d="M12 19V5M5 12l7-7 7 7" />
              </Icon>
            </button>
          </div>
        </div>
      </div>
    </footer>
  );
}