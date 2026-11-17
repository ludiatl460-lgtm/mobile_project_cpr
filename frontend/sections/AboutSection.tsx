import {
  CheckCircle2,
  Users,
  Wrench,
  Star,
  ArrowRight,
  ImageIcon,
} from "lucide-react";

const ABOUT_IMAGE = "/images/hero/about.png"; 

const highlights = [
  "ຊ່າງທຸກຄົນຜ່ານການກວດສອບຂໍ້ມູນ ແລະ ຄວາມຊຳນານ",
  "ຈັບຄູ່ກັບຊ່າງທີ່ຢູ່ໃກ້ທ່ານໄດ້ໄວ",
  "ລາຄາໂປ່ງໃສ ເຫັນຄ່າບໍລິການກ່ອນຕົກລົງ",
  "ມີການຮັບປະກັນຜົນງານຫຼັງການບໍລິການ",
];

const stats = [
  { icon: Users, value: "1,000+", label: "ລູກຄ້າທີ່ໄວ້ວາງໃຈ" },
  { icon: Wrench, value: "200+", label: "ຊ່າງໃນລະບົບ" },
  { icon: Star, value: "4.8", label: "ຄະແນນຄວາມພໍໃຈ" },
];

export default function AboutSection() {
  return (
    <section id="about" className="relative scroll-mt-16 overflow-hidden bg-white">
      {/* ແສງພື້ນຫຼັງຈາງໆ */}
      <div className="pointer-events-none absolute -left-32 top-10 h-72 w-72 rounded-full bg-indigo-100/70 blur-3xl" />
      <div className="pointer-events-none absolute -right-24 bottom-0 h-72 w-72 rounded-full bg-red-100/60 blur-3xl" />

      <div className="container relative mx-auto px-6 py-16 lg:px-10 lg:py-24">
        <div className="grid items-center gap-12 lg:grid-cols-2 lg:gap-16">
          {/* ===== ຮູບພາບ ===== */}
          <div className="relative mx-auto w-full max-w-xl lg:max-w-none">
            {/* ກອບຕົກແຕ່ງຫຼັງຮູບ */}
            <div className="absolute -left-4 -top-4 h-full w-full rounded-3xl border-2 border-red-500/60" />
            <div className="absolute -bottom-4 -right-4 h-2/3 w-2/3 rounded-3xl bg-indigo-950/10" />

            <div className="relative aspect-[4/3] overflow-hidden rounded-3xl bg-gradient-to-br from-indigo-100 to-indigo-50 shadow-xl shadow-indigo-950/15 ring-1 ring-black/5">
              {ABOUT_IMAGE ? (
                // eslint-disable-next-line @next/next/no-img-element
                <img
                  src={ABOUT_IMAGE}
                  alt="ກ່ຽວກັບພວກເຮົາ"
                  draggable={false}
                  className="h-full w-full select-none object-cover object-center"
                />
              ) : (
                <div className="flex h-full w-full flex-col items-center justify-center gap-3 text-indigo-300">
                  <ImageIcon className="h-14 w-14" strokeWidth={1.5} />
                  <span className="text-sm font-medium">ບ່ອນໃສ່ຮູບພາບ</span>
                </div>
              )}
            </div>

            {/* ປ້າຍລອຍ */}
            <div className="absolute -bottom-6 left-6 flex items-center gap-3 rounded-2xl bg-white px-5 py-4 shadow-xl shadow-indigo-950/15 ring-1 ring-black/5 sm:left-8">
              <div className="flex h-12 w-12 items-center justify-center rounded-xl bg-red-600 text-white">
                <Star className="h-6 w-6" />
              </div>
              <div>
                <p className="text-2xl font-bold leading-none text-indigo-950">
                  4.8/5
                </p>
                <p className="mt-1 text-sm text-gray-500">ຄວາມພໍໃຈຂອງລູກຄ້າ</p>
              </div>
            </div>
          </div>

          {/* ===== ເນື້ອຫາ ===== */}
          <div className="mt-6 lg:mt-0">
            <span className="inline-flex items-center rounded-full bg-red-50 px-4 py-1.5 text-sm font-semibold text-red-600 ring-1 ring-red-100">
              ກ່ຽວກັບພວກເຮົາ
            </span>

            <h2 className="mt-5 text-3xl font-bold leading-tight text-indigo-950 sm:text-4xl">
              ແພລດຟອມທີ່ເຊື່ອມຕໍ່ທ່ານ
              <span className="text-red-600"> ກັບຊ່າງທີ່ໄວ້ໃຈໄດ້</span>
            </h2>

            <p className="mt-5 text-base leading-relaxed text-gray-600 sm:text-lg">
              ພວກເຮົາສ້າງລະບົບນີ້ຂຶ້ນມາເພື່ອໃຫ້ການຫາຊ່າງເປັນເລື່ອງງ່າຍ ສະດວກ ແລະ
              ປອດໄພ. ທ່ານພຽງແຕ່ແຈ້ງບັນຫາ ລະບົບຈະຈັບຄູ່ກັບຊ່າງທີ່ເໝາະສົມ ແລະ
              ຕິດຕາມຜົນງານຈົນຮຽບຮ້ອຍ ໂດຍບໍ່ຕ້ອງກັງວົນເລື່ອງຄວາມຖືກຕ້ອງຂອງຂໍ້ມູນ
              ຫຼື ລາຄາທີ່ບໍ່ເປັນທຳ.
            </p>

            <ul className="mt-7 space-y-3.5">
              {highlights.map((text) => (
                <li key={text} className="flex items-start gap-3">
                  <CheckCircle2 className="mt-0.5 h-6 w-6 shrink-0 text-red-600" />
                  <span className="text-indigo-900">{text}</span>
                </li>
              ))}
            </ul>

            {/* ສະຖິຕິ */}
            <div className="mt-9 grid grid-cols-3 gap-3 sm:gap-4">
              {stats.map(({ icon: Icon, value, label }) => (
                <div
                  key={label}
                  className="rounded-2xl border border-indigo-100 bg-indigo-50/50 p-4 text-center transition hover:-translate-y-1 hover:border-red-200 hover:bg-white hover:shadow-lg hover:shadow-indigo-950/10"
                >
                  <Icon className="mx-auto h-6 w-6 text-red-600" />
                  <p className="mt-2 text-xl font-bold text-indigo-950 sm:text-2xl">
                    {value}
                  </p>
                  <p className="mt-0.5 text-xs text-gray-500 sm:text-sm">
                    {label}
                  </p>
                </div>
              ))}
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}