"use client";
import AboutSection from "@/sections/AboutSection";
import HomeSection from "@/sections/HomeSection";
import Link from "next/link";
import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import RegisterSection from "@/sections/RegisterSection";
import DownloadSection from "@/sections/DownloadSection";
import FooterSection from "@/sections/FooterSection";

const menu = [
  { name: "ໜ້າຫຼັກ", path: "#home" },
  { name: "ກ່ຽວກັບເຮົາ", path: "#about" },
  { name: "ເງື່ອນໄຂ ແລະ ການສະໝັກ", path: "#register" },
  { name: "ດາວໂຫລດແອັບ", path: "#download" },
  { name: "ຂໍ້ມູນຕິດຕໍ່", path: "#footer" },
];

const ADMIN_LOGIN_PATH = "/login"; 
const AD_IMAGE = "/images/hero/first.png"; 
const AD_LINK = ""; 

function UserShieldIcon({ className = "h-4 w-4" }: { className?: string }) {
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
      <path d="M12 3l7 3v5c0 4.5-3 8.5-7 10-4-1.5-7-5.5-7-10V6l7-3z" />
      <circle cx="12" cy="10" r="2.5" />
      <path d="M7.5 17c.8-2 2.5-3 4.5-3s3.7 1 4.5 3" />
    </svg>
  );
}

function AdPopup({ onClose }: { onClose: () => void }) {
  // ກົດ Esc ເພື່ອປິດ + ລັອກບໍ່ໃຫ້ເລື່ອນໜ້າຫຼັງ popup ຕອນເປີດຢູ່
  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if (e.key === "Escape") onClose();
    };
    window.addEventListener("keydown", onKey);
    const prevOverflow = document.body.style.overflow;
    document.body.style.overflow = "hidden";
    return () => {
      window.removeEventListener("keydown", onKey);
      document.body.style.overflow = prevOverflow;
    };
  }, [onClose]);

  const image = (
    // eslint-disable-next-line @next/next/no-img-element
    <img
      src={AD_IMAGE}
      alt="ໂຄສະນາ"
      className="max-h-[80vh] w-full rounded-2xl object-contain shadow-2xl"
    />
  );

  return (
    <div
      className="fixed inset-0 z-[100] flex items-center justify-center bg-black/90 p-4"
      onClick={onClose}
      role="dialog"
      aria-modal="true"
      aria-label="ໂຄສະນາ"
    >
      <div
        className="relative w-full max-w-md"
        onClick={(e) => e.stopPropagation()}
      >
        {/* ປຸ່ມປິດ */}
        <button
          onClick={onClose}
          aria-label="ປິດໂຄສະນາ"
          className="absolute -right-2 -top-2 z-10 flex h-10 w-10 items-center justify-center rounded-full bg-white text-xl font-bold text-red-600 shadow-lg transition hover:bg-red-600 hover:text-white active:scale-90"
        >
          ✕
        </button>

        {AD_LINK ? (
          <a href={AD_LINK} target="_blank" rel="noopener noreferrer">
            {image}
          </a>
        ) : (
          image
        )}

        <button
          onClick={onClose}
          className="mt-3 w-full rounded-lg bg-white/90 py-2 font-bold text-indigo-950 transition hover:bg-white active:scale-95"
        >
          ປິດ
        </button>
      </div>
    </div>
  );
}

export default function Home() {
  const [activeMenu, setActiveMenu] = useState<number>(0);
  const [open, setOpen] = useState<boolean>(false);
  const [showAd, setShowAd] = useState<boolean>(true);
  const router = useRouter();

  const handleSelect = (index: number) => {
    const { path } = menu[index];
    setActiveMenu(index);
    setOpen(false);

    if (path.startsWith("#")) {
      document
        .getElementById(path.slice(1))
        ?.scrollIntoView({ behavior: "smooth", block: "start" });
    } else {
      router.push(path);
    }
  };

  // Scroll spy: ປ່ຽນເມນູ active ຕາມ section ທີ່ກຳລັງເບິ່ງ
  useEffect(() => {
    const targets = menu
      .map((m, index) => ({ index, id: m.path.startsWith("#") ? m.path.slice(1) : null }))
      .filter((t): t is { index: number; id: string } => t.id !== null);

    const observer = new IntersectionObserver(
      (entries) => {
        entries.forEach((entry) => {
          if (entry.isIntersecting) {
            const found = targets.find((t) => t.id === entry.target.id);
            if (found) setActiveMenu(found.index);
          }
        });
      },
      { rootMargin: "-40% 0px -55% 0px" }
    );

    targets.forEach(({ id }) => {
      const el = document.getElementById(id);
      if (el) observer.observe(el);
    });

    return () => observer.disconnect();
  }, []);

  return (
    <main className="flex min-h-screen w-full flex-col">
      {/* Popup ໂຄສະນາ: ສະແດງກ່ອນເຂົ້າໜ້າເວັບ */}
      {showAd && <AdPopup onClose={() => setShowAd(false)} />}

      <header className="sticky top-0 z-50 bg-white shadow-xl">
        <nav className="container mx-auto flex items-center justify-between px-4 py-3 text-[14px] md:px-5 md:text-[16px]">
          {/* ໂລໂກ້ */}
          <h1 className="text-[18px] font-bold tracking-wide text-red-600 md:text-[20px]">
            HERO MAN
          </h1>

          {/* ເມນູຈໍໃຫຍ່ */}
          <ul className="hidden cursor-pointer items-center space-x-1 font-bold lg:flex">
            {menu.map((item, index) => (
              <li
                key={index}
                onClick={() => handleSelect(index)}
                className={
                  activeMenu === index
                    ? "rounded-lg bg-red-600 px-3 py-2 text-white"
                    : "transform rounded-lg px-3 py-2 text-indigo-900 transition duration-150 hover:scale-95 hover:bg-indigo-50 hover:text-indigo-950"
                }
              >
                {item.name}
              </li>
            ))}
          </ul>

          <div className="flex items-center gap-2">
            {/* ປຸ່ມແອັດມິນ (ຈໍໃຫຍ່) */}
            <Link
              href={ADMIN_LOGIN_PATH}
              className="hidden items-center gap-2 rounded-lg bg-indigo-950 px-4 py-2 font-bold text-white shadow-sm transition duration-150 hover:bg-indigo-900 active:scale-95 lg:inline-flex"
            >
              <UserShieldIcon />
              ເຂົ້າສູ່ລະບົບແອັດມິນ
            </Link>

            {/* ປຸ່ມແອັດມິນ (ມືຖື: ສະແດງເປັນໄອຄອນ) */}
            <Link
              href={ADMIN_LOGIN_PATH}
              aria-label="ເຂົ້າສູ່ລະບົບແອັດມິນ"
              className="inline-flex h-10 w-10 items-center justify-center rounded-lg bg-indigo-950 text-white transition active:scale-95 lg:hidden"
            >
              <UserShieldIcon className="h-5 w-5" />
            </Link>

            {/* ປຸ່ມ hamburger */}
            <button
              onClick={() => setOpen((v) => !v)}
              aria-label="ເປີດ/ປິດເມນູ"
              aria-expanded={open}
              className="inline-flex h-10 w-10 flex-col items-center justify-center gap-1.5 rounded-lg border border-indigo-100 transition hover:bg-indigo-50 lg:hidden"
            >
              <span
                className={`h-0.5 w-5 rounded bg-indigo-900 transition-all duration-300 ${
                  open ? "translate-y-2 rotate-45" : ""
                }`}
              />
              <span
                className={`h-0.5 w-5 rounded bg-indigo-900 transition-all duration-300 ${
                  open ? "opacity-0" : ""
                }`}
              />
              <span
                className={`h-0.5 w-5 rounded bg-indigo-900 transition-all duration-300 ${
                  open ? "-translate-y-2 -rotate-45" : ""
                }`}
              />
            </button>
          </div>
        </nav>

        {/* ເມນູມືຖື/ແທັບເລັດ */}
        <div
          className={`grid transition-all duration-300 ease-in-out lg:hidden ${
            open ? "grid-rows-[1fr] border-t border-indigo-50" : "grid-rows-[0fr]"
          }`}
        >
          <div className="overflow-hidden">
            <ul className="container mx-auto flex flex-col gap-1 px-4 py-3 font-bold">
              {menu.map((item, index) => (
                <li
                  key={index}
                  onClick={() => handleSelect(index)}
                  className={
                    activeMenu === index
                      ? "cursor-pointer rounded-lg bg-red-600 px-4 py-3 text-white"
                      : "cursor-pointer rounded-lg px-4 py-3 text-indigo-900 transition hover:bg-indigo-50"
                  }
                >
                  {item.name}
                </li>
              ))}
            </ul>
          </div>
        </div>
      </header>
      <HomeSection />
      <AboutSection />
      <RegisterSection/>
      <DownloadSection/>
      <FooterSection/>
    </main>
  );
}