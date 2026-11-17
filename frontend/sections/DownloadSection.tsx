import {
  Smartphone,
  Download,
  MapPin,
  BellRing,
  ShieldCheck,
  ImageIcon,
  type LucideIcon,
} from "lucide-react";

// ໃສ່ path ຮູບໜ້າຈໍແອັບ (ແນະນຳອັດຕາສ່ວນ 9:19 ເຊັ່ນ 1080x2280)
// ເຊັ່ນ "/images/app/screen1.png"
const APP_SCREENS = [
  "", // ຮູບຊ້າຍ
  "", // ຮູບກາງ (ໂຟກັສ)
  "", // ຮູບຂວາ
];

// ລິ້ງດາວໂຫຼດ (ປະຫວ່າງໄວ້ = ປຸ່ມຈະຖືກປິດ ແລະ ສະແດງ "ເຮັດໄວໆນີ້")
const APP_STORE_URL = "";
const PLAY_STORE_URL = "";

const features: { icon: LucideIcon; title: string; desc: string }[] = [
  { icon: MapPin, title: "ຄົ້ນຫາຊ່າງໃກ້ທ່ານ", desc: "ຈັບຄູ່ກັບຊ່າງທີ່ຢູ່ໃກ້ທີ່ສຸດແບບທັນທີ" },
  { icon: BellRing, title: "ຕິດຕາມສະຖານະງານ", desc: "ແຈ້ງເຕືອນທຸກຂັ້ນຕອນຜ່ານໂທລະສັບ" },
  { icon: ShieldCheck, title: "ຈ່າຍຜ່ານລະບົບປອດໄພ", desc: "ເງິນຂອງທ່ານໄດ້ຮັບການປົກປ້ອງ" },
];

function StoreButton({
  href,
  small,
  big,
}: {
  href: string;
  small: string;
  big: string;
}) {
  const disabled = !href;
  const cls = `group inline-flex min-w-[190px] items-center gap-3 rounded-2xl px-5 py-3 text-left transition active:scale-95 ${
    disabled
      ? "cursor-not-allowed bg-gray-100 text-gray-400 ring-1 ring-gray-200"
      : "bg-indigo-950 text-white shadow-lg shadow-indigo-950/20 hover:bg-red-600"
  }`;

  const inner = (
    <>
      <Download className="h-7 w-7 shrink-0" />
      <span className="leading-tight">
        <span className="block text-xs opacity-80">
          {disabled ? "ເຮັດໄວໆນີ້" : small}
        </span>
        <span className="block text-lg font-bold">{big}</span>
      </span>
    </>
  );

  return disabled ? (
    <span className={cls} aria-disabled="true">
      {inner}
    </span>
  ) : (
    <a href={href} target="_blank" rel="noopener noreferrer" className={cls}>
      {inner}
    </a>
  );
}

function Phone({
  src,
  alt,
  className = "",
}: {
  src: string;
  alt: string;
  className?: string;
}) {
  return (
    <div
      className={`relative aspect-[9/19] overflow-hidden rounded-[2rem] border-[6px] border-slate-900 bg-slate-900 shadow-2xl shadow-indigo-950/30 ring-1 ring-black/10 sm:rounded-[2.4rem] sm:border-[8px] ${className}`}
    >
      {/* ຮອຍຂີດ (notch) */}
      <div className="absolute left-1/2 top-1.5 z-10 h-4 w-1/3 -translate-x-1/2 rounded-full bg-slate-900" />
      {src ? (
        // eslint-disable-next-line @next/next/no-img-element
        <img
          src={src}
          alt={alt}
          draggable={false}
          className="h-full w-full select-none object-cover object-top"
        />
      ) : (
        <div className="flex h-full w-full flex-col items-center justify-center gap-2 bg-gradient-to-b from-indigo-800 to-indigo-950 text-indigo-300/70">
          <ImageIcon className="h-8 w-8" strokeWidth={1.5} />
          <span className="text-xs font-medium">ຮູບແອັບ</span>
        </div>
      )}
    </div>
  );
}

export default function DownloadSection() {
  return (
    <section
      id="download"
      className="relative scroll-mt-16 overflow-hidden bg-white"
    >
      {/* ແສງພື້ນຫຼັງຈາງໆ */}
      <div className="pointer-events-none absolute -left-24 top-0 h-80 w-80 rounded-full bg-indigo-100/70 blur-3xl" />
      <div className="pointer-events-none absolute -right-24 bottom-0 h-80 w-80 rounded-full bg-red-100/60 blur-3xl" />

      <div className="container relative mx-auto px-6 py-16 lg:px-10 lg:py-24">
        <div className="grid items-center gap-14 lg:grid-cols-2 lg:gap-10">
          {/* ===== ເນື້ອຫາ ===== */}
          <div className="text-center lg:text-left">
            <span className="inline-flex items-center gap-2 rounded-full bg-red-50 px-4 py-1.5 text-sm font-semibold text-red-600 ring-1 ring-red-100">
              <Smartphone className="h-4 w-4" />
              ດາວໂຫຼດແອັບ
            </span>

            <h2 className="mt-5 text-3xl font-bold leading-tight text-indigo-950 sm:text-4xl lg:text-5xl">
              ຫາຊ່າງງ່າຍໆ
              <span className="text-red-600"> ພຽງປາຍນິ້ວ</span>
            </h2>

            <p className="mx-auto mt-5 max-w-xl text-base leading-relaxed text-gray-600 sm:text-lg lg:mx-0">
              ດາວໂຫຼດແອັບເພື່ອແຈ້ງບັນຫາ, ຕິດຕາມຊ່າງ ແລະ ຈັດການງານບໍລິການໄດ້ທຸກທີ່ທຸກເວລາ
              ຮອງຮັບທັງ iOS ແລະ Android.
            </p>

            <ul className="mx-auto mt-8 max-w-xl space-y-4 text-left lg:mx-0">
              {features.map(({ icon: Icon, title, desc }) => (
                <li key={title} className="flex items-start gap-4">
                  <div className="flex h-12 w-12 shrink-0 items-center justify-center rounded-xl bg-indigo-50 ring-1 ring-indigo-100">
                    <Icon className="h-6 w-6 text-red-600" />
                  </div>
                  <div>
                    <p className="font-semibold text-indigo-950">{title}</p>
                    <p className="mt-0.5 text-sm text-gray-600">{desc}</p>
                  </div>
                </li>
              ))}
            </ul>

            <div className="mt-9 flex flex-col items-center gap-3 sm:flex-row sm:justify-center lg:justify-start">
              <StoreButton href={APP_STORE_URL} small="ດາວໂຫຼດຜ່ານ" big="App Store" />
              <StoreButton href={PLAY_STORE_URL} small="ດາວໂຫຼດຜ່ານ" big="Google Play" />
            </div>
          </div>

          {/* ===== ຮູບແອັບ (ໂທລະສັບ 3 ເຄື່ອງ) ===== */}
          <div className="relative mx-auto flex w-full max-w-[560px] items-center justify-center py-6">
            {/* ວົງແສງຫຼັງໂທລະສັບ */}
            <div className="pointer-events-none absolute left-1/2 top-1/2 h-[80%] w-[80%] -translate-x-1/2 -translate-y-1/2 rounded-full bg-gradient-to-br from-red-200/60 to-indigo-200/60 blur-3xl" />

            <Phone
              src={APP_SCREENS[0]}
              alt="ໜ້າຈໍແອັບ 1"
              className="relative z-10 -mr-8 w-[30%] -rotate-6 translate-y-6 opacity-90 sm:-mr-10"
            />
            <Phone
              src={APP_SCREENS[1]}
              alt="ໜ້າຈໍແອັບ 2"
              className="relative z-20 w-[38%] scale-105"
            />
            <Phone
              src={APP_SCREENS[2]}
              alt="ໜ້າຈໍແອັບ 3"
              className="relative z-10 -ml-8 w-[30%] rotate-6 translate-y-6 opacity-90 sm:-ml-10"
            />
          </div>
        </div>
      </div>
    </section>
  );
}