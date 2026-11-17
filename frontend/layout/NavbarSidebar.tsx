'use client';

import { useEffect, useRef, useState, type ReactNode } from 'react';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { useRouter } from 'next/navigation';
import {
  Briefcase,
  CalendarDays,
  ClipboardList,
  Home,
  LogOut,
  Menu,
  TrendingUp,
  Trophy,
  User,
  UserCheck,
  Users,
  X,
  type LucideIcon,
} from 'lucide-react';

const MENUS: { href: string; label: string; icon: LucideIcon }[] = [
  { href: '/dashboard', label: 'ໜ້າຫຼັກ', icon: Home },
  { href: '/user', label: 'ຈັດການຜູ້ໃຊ້ (ADMIN)', icon: Users },
  { href: '/approval', label: 'ອະນຸມັດຊ່າງ', icon: UserCheck },
  { href: '/job', label: 'ຈັດການຂໍ້ມູນອາຊີບ', icon: Briefcase },
  { href: '/booking-report', label: 'ລາຍງານສະຖານະໃບບິນ', icon: ClipboardList },
  { href: '/income-report', label: 'ລາຍງານລາຍຮັບ', icon: TrendingUp },
  { href: '/top-mechanic', label: 'ອັນດັບຊ່າງໄດ້ຮັບງານດີ', icon: Trophy },
];

const CURRENT_USER = {
  name: 'ສົມໃຈ ວົງສະຫວັນ',
  email: 'somjai@example.com',
  role: 'ຜູ້ດູແລລະບົບ',
  lastLogin: '02/11/2026 08:15',
};

const isMenuActive = (pathname: string, href: string) =>
  href === '/' ? pathname === '/' : pathname === href || pathname.startsWith(`${href}/`);

export default function NavbarSidebar({ children }: { children?: ReactNode }) {
  const pathname = usePathname() ?? '/';
  const [sidebarOpen, setSidebarOpen] = useState(false);
  const [userOpen, setUserOpen] = useState(false);
  const [now, setNow] = useState<Date | null>(null);
  const userRef = useRef<HTMLDivElement>(null);
  const router = useRouter();
  const activeMenu = MENUS.find((m) => isMenuActive(pathname, m.href)) ?? MENUS[0];
  useEffect(() => {
    setSidebarOpen(false);
    setUserOpen(false);
  }, [pathname]);

  useEffect(() => {
    setNow(new Date());
    const timer = setInterval(() => setNow(new Date()), 1000);
    return () => clearInterval(timer);
  }, []);

  useEffect(() => {
    const onClick = (e: MouseEvent) => {
      if (userRef.current && !userRef.current.contains(e.target as Node)) setUserOpen(false);
    };
    const onKey = (e: KeyboardEvent) => {
      if (e.key === 'Escape') {
        setUserOpen(false);
        setSidebarOpen(false);
      }
    };
    document.addEventListener('mousedown', onClick);
    document.addEventListener('keydown', onKey);
    return () => {
      document.removeEventListener('mousedown', onClick);
      document.removeEventListener('keydown', onKey);
    };
  }, []);

  const dateText = now
    ? now.toLocaleDateString('lo-LA', { weekday: 'long', day: 'numeric', month: 'long', year: 'numeric' })
    : '';
  const timeText = now ? now.toLocaleTimeString('en-GB') : '';

  const initials = CURRENT_USER.name.replace(/[^\p{L}]/gu, '').slice(0, 1);

  return (
    <div className="min-h-screen bg-slate-50 lg:pl-72">
      {sidebarOpen && (
        <div
          className="fixed inset-0 z-30 bg-indigo-950/60 backdrop-blur-sm lg:hidden"
          onClick={() => setSidebarOpen(false)}
          aria-hidden="true"
        />
      )}
      <aside
        className={`fixed inset-y-0 left-0 z-40 flex w-72 flex-col bg-indigo-950 text-indigo-100 transition-transform duration-300 ease-out lg:translate-x-0 ${
          sidebarOpen ? 'translate-x-0' : '-translate-x-full'
        }`}
        aria-label="ເມນູຫຼັກ"
      >
        <div className="mt-2 mb-5 flex h-16 shrink-0 items-center justify-between border-b border-white/10 px-5">
          <div className="flex flex-col items-center mb-3">
            <span className="text-lg font-semibold tracking-wide text-white">ລະບົບຈັດການ</span>
            <span className="text-lg font-semibold tracking-wide text-white">HERO MAN</span>
          </div>
          <button
            type="button"
            onClick={() => setSidebarOpen(false)}
            className="rounded-md p-1.5 text-indigo-200 hover:bg-white/10 hover:text-white focus:outline-none focus-visible:ring-2 focus-visible:ring-white lg:hidden"
            aria-label="ປິດເມນູ"
          >
            <X className="h-5 w-5" />
          </button>
        </div>

        <nav className="flex-1 space-y-1 overflow-y-auto px-3 py-4">
          {MENUS.map(({ href, label, icon: MenuIcon }) => {
            const isActive = isMenuActive(pathname, href);
            return (
              <Link
                key={href}
                href={href}
                onClick={() => setSidebarOpen(false)}
                aria-current={isActive ? 'page' : undefined}
                className={`flex w-full items-center gap-3 rounded-lg px-3 py-3 text-left text-sm font-medium transition-colors focus:outline-none focus-visible:ring-2 focus-visible:ring-white ${
                  isActive
                    ? 'bg-red-600 text-white shadow-md shadow-red-900/30'
                    : 'text-indigo-200 hover:bg-white/10 hover:text-white'
                }`}
              >
                <MenuIcon className="h-5 w-5 shrink-0" />
                <span className="truncate">{label}</span>
              </Link>
            );
          })}
        </nav>

        <div className="border-t border-white/10 p-3">
          <button onClick={()=>{
                  localStorage.clear();
                  router.replace("/login")
                }}
            type="button"
            className="flex cursor-pointer w-full items-center gap-3 rounded-lg px-3 py-2.5 text-sm font-medium text-indigo-200 transition-colors hover:bg-white/10 hover:text-white focus:outline-none focus-visible:ring-2 focus-visible:ring-white"
          >
            <LogOut className="h-5 w-5 shrink-0" />
            ອອກຈາກລະບົບ
          </button>
        </div>
      </aside>
      <header className="sticky top-0 z-20 flex h-16 items-center gap-3 border-b-2 shadow-md border-slate-200 bg-white/90 px-4 backdrop-blur sm:px-6">
        <button
          type="button"
          onClick={() => setSidebarOpen(true)}
          className="rounded-md p-2 text-indigo-950 hover:bg-slate-100 focus:outline-none focus-visible:ring-2 focus-visible:ring-indigo-950 lg:hidden"
          aria-label="ເປີດເມນູ"
        >
          <Menu className="h-6 w-6" />
        </button>
        <div className="min-w-0 flex-1">
          <h1 className="truncate text-base font-semibold text-indigo-950 sm:text-lg">{activeMenu.label}</h1>
          <p className="hidden truncate text-xs text-slate-500 sm:block">ໜ້າປັດຈຸບັນ</p>
        </div>
        <div className="flex items-center gap-2 text-right text-slate-600">
          <CalendarDays className="hidden h-5 w-5 text-indigo-950 md:block" />
          <div className="leading-tight">
            <p className="hidden text-sm font-medium text-indigo-950 md:block">{dateText}</p>
            <p className="text-xs tabular-nums text-slate-500 md:text-sm">{timeText}</p>
          </div>
        </div>
        <div className="relative" ref={userRef}>
          <button
            type="button"
            onClick={() => setUserOpen((v) => !v)}
            aria-haspopup="menu"
            aria-expanded={userOpen}
            aria-label="ຂໍ້ມູນຜູ້ໃຊ້"
            className="flex h-10 w-10 items-center justify-center rounded-full bg-indigo-950 text-white ring-2 ring-transparent transition hover:ring-red-600 focus:outline-none focus-visible:ring-red-600"
          >
            <User className="h-5 w-5" />
          </button>

          {userOpen && (
            <div
              role="menu"
              className="absolute right-0 mt-2 w-72 max-w-[calc(100vw-2rem)] overflow-hidden rounded-xl border border-slate-200 bg-white shadow-xl"
            >
              <div className="flex items-center gap-3 bg-indigo-950 p-4 text-white">
                <div className="flex h-12 w-12 shrink-0 items-center justify-center rounded-full bg-red-600 text-lg font-semibold">
                  {initials}
                </div>
                <div className="min-w-0">
                  <p className="truncate font-semibold">{CURRENT_USER.name}</p>
                  <p className="truncate text-xs text-indigo-200">{CURRENT_USER.email}</p>
                </div>
              </div>
              <dl className="space-y-2 p-4 text-sm">
                <div className="flex justify-between gap-3">
                  <dt className="text-slate-500">ສິດທິ</dt>
                  <dd className="font-medium text-indigo-950">{CURRENT_USER.role}</dd>
                </div>
                <div className="flex justify-between gap-3">
                  <dt className="text-slate-500">ເຂົ້າລະບົບຄັ້ງລ່າສຸດ</dt>
                  <dd className="font-medium tabular-nums text-indigo-950">{CURRENT_USER.lastLogin}</dd>
                </div>
              </dl>
              <div className="border-t border-slate-100 p-2">
                <button onClick={()=>{
                  localStorage.clear();
                  router.replace("/login")
                }}
                  type="button"
                  role="menuitem"
                  className="flex cursor-pointer w-full items-center gap-2 rounded-lg px-3 py-2 text-sm font-medium text-red-600 hover:bg-red-50 focus:outline-none focus-visible:ring-2 focus-visible:ring-red-600"
                >
                  <LogOut className="h-4 w-4" />
                  ອອກຈາກລະບົບ
                </button>
              </div>
            </div>
          )}
        </div>
      </header>
      <main className="p-4 sm:p-6">{children}</main>
    </div>
  );
}