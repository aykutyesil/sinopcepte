"use client";

import Link from "next/link";
import { BrandMark } from "./BrandMark";
import { avatarEmoji } from "@/lib/avatars";
import { useState } from "react";
import type { AuthUser, FeedFilter, LiveEvent } from "@/lib/types";
import { sortEventsNewestFirst } from "@/lib/feed";
import { EventCard } from "./EventCard";
import { isAdmin as hasAdminRole, logout } from "@/lib/client-api";
import { useSecretClick } from "@/hooks/useSecretClick";
import { useNotifications } from "@/hooks/useNotifications";
import { useFeatures } from "@/hooks/useFeatures";
import { FILTER_FEATURE, isOn } from "@/lib/features";

import { Modal } from "@/components/Modal";
// Legacy sol dock (index.html:76-139).

const NAV: { filter: FeedFilter; icon: string; label: string; short: string; badge?: string }[] = [
  { filter: "mekan", icon: "🍸", label: "Mekan Rehberi", short: "Mekanlar", badge: "ANA" },
  { filter: "itiraf", icon: "🤫", label: "Akış", short: "Akış" },
  { filter: "okeye4", icon: "🀄", label: "Okeye 4. Masaları", short: "Okey" },
  { filter: "ilan", icon: "🏷️", label: "2. El & Öğrenci Pazarı", short: "Pazar" },
  { filter: "kampus", icon: "🎓", label: "SNÜ Kampüs & Notlar", short: "Kampüs" },
  { filter: "dolmus", icon: "🚐", label: "Dolmuş Saatleri", short: "Dolmuş" },
  { filter: "isler", icon: "💼", label: "İş İlanları & Usta", short: "İşler" },
];

const ACTIVE =
  "w-full p-2 sm:p-2.5 rounded-xl sm:rounded-2xl bg-rose-600 text-[#fff] font-bold text-xs flex items-center justify-center md:justify-start gap-3 transition shadow-md shadow-rose-500/25";

const TOOL =
  "w-full min-w-0 p-2 sm:p-2.5 rounded-xl sm:rounded-2xl bg-slate-100 hover:bg-slate-200/80 dark:bg-slate-900 dark:hover:bg-slate-800 text-slate-700 dark:text-slate-300 text-xs font-bold flex items-center justify-center md:justify-start gap-2 transition";

const INACTIVE =
  "w-full p-2 sm:p-2.5 rounded-xl sm:rounded-2xl text-slate-600 dark:text-slate-400 hover:text-slate-950 dark:hover:text-white hover:bg-slate-100 dark:hover:bg-slate-900 font-semibold text-xs flex items-center justify-center md:justify-start gap-3 transition";

export function Dock({
  filter,
  onFilter,
  onSecretTrigger,
  onOpenNotifications,
  me,
  events = [],
}: {
  events?: readonly LiveEvent[];
  filter: FeedFilter;
  onFilter: (f: FeedFilter) => void;
  onSecretTrigger: () => void;
  onOpenNotifications?: () => void;
  /** `undefined` = oturum durumu henüz bilinmiyor (yer tutucu), `null` = oturum yok. */
  me: AuthUser | null | undefined;
}) {
  const isAdmin = hasAdminRole(me ?? null);
  const secretClick = useSecretClick(onSecretTrigger);
  const onLogoClick = isAdmin ? onSecretTrigger : secretClick;
  const { unreadCount } = useNotifications();
  const features = useFeatures();

  return (
    <>
    <MobileTabBar
      items={NAV.filter((n) => isOn(features, FILTER_FEATURE[n.filter]))}
      filter={filter}
      onFilter={onFilter}
      onOpenNotifications={onOpenNotifications}
      unreadCount={unreadCount}
      me={me}
    />
    <aside className="hidden sm:flex w-20 md:w-60 shrink-0 border-r border-slate-800/80 bg-[#F4F8FA] p-2 sm:p-4 flex-col justify-between sticky top-0 h-screen self-start overflow-y-auto no-scrollbar z-30">
      <div>
        {/* Marka / Logo (Admin için tek tık, diğerleri için 3 Tık) */}
        <div
          className="flex items-center space-x-3 cursor-pointer select-none mb-3 sm:mb-5 px-0.5 sm:px-1"
          onClick={onLogoClick}
          title={isAdmin ? "Yönetim Panelini Aç (Tek Tık)" : "SinopCepte Yönetici Girişi İçin 3 Tık"}
          data-testid="secret-logo"
        >
          <BrandMark size={40} className="w-9 h-9 sm:w-10 sm:h-10 shadow-md" />
          <div className="hidden md:block">
            <span className="text-lg font-black tracking-tight text-slate-900 dark:text-white font-display">
              Sinop<span className="text-rose-500">Cepte</span>
            </span>
            <span className="block text-[9px] font-mono text-cyan-600 dark:text-cyan-400 font-bold uppercase">Sinop Şehir Rehberi</span>
          </div>
        </div>

        {/* 🛡️ ADMIN PANELİ BUTONU (Yöneticiler için doğrudan erişim) */}
        {isAdmin && (
          <div className="mb-2">
            <button
              type="button"
              onClick={onSecretTrigger}
              className="w-full p-2 sm:p-2.5 rounded-xl sm:rounded-2xl bg-gradient-to-r from-amber-50 to-orange-50 dark:from-amber-500/20 dark:via-orange-500/20 dark:to-amber-600/30 border border-amber-300 dark:border-amber-500/50 hover:border-amber-400 text-amber-800 dark:text-amber-300 font-bold text-xs flex items-center justify-center md:justify-start gap-2.5 transition group shadow-xs active:scale-98"
              title="Yönetim Panelini Aç"
              aria-label="Yönetim Paneli"
            >
              <span className="text-base sm:text-lg group-hover:scale-110 transition shrink-0">🛡️</span>
              <span className="hidden md:inline font-bold truncate">Yönetim Paneli</span>
            </button>
          </div>
        )}

        {/* 🔔 BİLDİRİMLER BUTONU (Öne Çıkarılmış) */}
        <div className="mb-3">
          <button
            type="button"
            onClick={onOpenNotifications}
            aria-label={unreadCount > 0 ? `Bildirimler, ${unreadCount} yeni` : "Bildirimler"}
            className="w-full p-2 sm:p-2.5 rounded-xl sm:rounded-2xl bg-gradient-to-r from-rose-50/80 via-purple-50/60 to-slate-100 dark:from-rose-950/80 dark:via-purple-950/50 dark:to-slate-900 border border-rose-200 dark:border-rose-500/50 hover:border-rose-300 dark:hover:border-rose-400 text-slate-800 dark:text-slate-100 font-bold text-xs flex items-center justify-center md:justify-between transition group shadow-xs active:scale-98"
            title="Bildirimler"
          >
            <div className="flex items-center gap-2.5 min-w-0">
              <span className="text-base sm:text-lg group-hover:scale-110 transition shrink-0">🔔</span>
              <span className="hidden md:inline font-bold truncate">Bildirimler</span>
            </div>
            {unreadCount > 0 ? (
              <span className="px-1.5 py-0.5 rounded-full bg-rose-600 text-[#fff] text-[10px] font-black animate-pulse shadow shrink-0">
                {unreadCount}
              </span>
            ) : (
              <span className="hidden md:inline text-[10px] text-slate-500 dark:text-slate-400 font-mono">0</span>
            )}
          </button>
        </div>

        {/* Dikey Menü Butonları */}
        <nav className="space-y-1.5">
          {NAV.filter((n) => isOn(features, FILTER_FEATURE[n.filter])).map((n) => (
            <button
              key={n.filter}
              type="button"
              onClick={() => onFilter(n.filter)}
              className={filter === n.filter ? ACTIVE : INACTIVE}
              title={n.label}
              aria-label={n.label}
              aria-pressed={filter === n.filter}
            >
              <span className="text-base shrink-0">{n.icon}</span>
              <span className="hidden md:inline truncate">{n.label}</span>
              {n.badge && (
                <span className="hidden md:inline text-[9px] font-mono font-bold px-1.5 py-0.5 rounded-full bg-amber-400 text-slate-950 ml-auto shrink-0 shadow-xs">
                  {n.badge}
                </span>
              )}
            </button>
          ))}
        </nav>

        <LiveEventsList events={events} />
      </div>

      {/* Alt Araçlar: Hesap */}
      <div className="pt-3 border-t border-slate-800/80">
        <AccountButton me={me} />
      </div>
    </aside>
    </>
  );
}

/** Telefonda alt sekme çubuğu: ikon + yazı. Sol şerit telefonda gizli. */
function MobileTabBar({
  items,
  filter,
  onFilter,
  onOpenNotifications,
  unreadCount,
  me,
}: {
  items: typeof NAV;
  filter: FeedFilter;
  onFilter: (f: FeedFilter) => void;
  onOpenNotifications?: () => void;
  unreadCount: number;
  me: AuthUser | null | undefined;
}) {
  const handle = me ? me.handle || me.username : "";
  const cell =
    "flex min-w-[64px] flex-1 flex-col items-center justify-center gap-0.5 px-1 py-1.5 text-[11px] font-semibold leading-tight";
  return (
    <nav
      aria-label="Ana menü"
      className="sm:hidden fixed inset-x-0 bottom-0 z-40 flex overflow-x-auto no-scrollbar border-t border-slate-200 bg-[#FFFFFF] pb-[env(safe-area-inset-bottom)] shadow-[0_-4px_16px_-8px_rgba(11,58,74,0.25)]"
    >
      {items.map((n) => {
        const active = filter === n.filter;
        return (
          <button
            key={n.filter}
            type="button"
            onClick={() => onFilter(n.filter)}
            aria-current={active ? "page" : undefined}
            className={`${cell} ${active ? "text-rose-700" : "text-slate-600"}`}
          >
            <span aria-hidden="true" className="text-lg leading-none">{n.icon}</span>
            <span>{n.short}</span>
          </button>
        );
      })}
      <button
        type="button"
        onClick={onOpenNotifications}
        aria-label={unreadCount > 0 ? `Bildirimler, ${unreadCount} yeni` : "Bildirimler"}
        className={`${cell} relative text-slate-600`}
      >
        <span aria-hidden="true" className="text-lg leading-none">🔔</span>
        <span>Bildirim</span>
        {unreadCount > 0 && (
          <span aria-hidden="true" className="absolute right-3 top-1 rounded-full bg-rose-700 px-1.5 text-[10px] font-black text-[#fff]">
            {unreadCount}
          </span>
        )}
      </button>
      {handle ? (
        <Link href={`/u/${handle}`} className={`${cell} text-slate-600`}>
          <span aria-hidden="true" className="text-lg leading-none">{avatarEmoji(me?.avatar)}</span>
          <span>Profil</span>
        </Link>
      ) : (
        <Link href="/giris" className={`${cell} text-slate-600`}>
          <span aria-hidden="true" className="text-lg leading-none">🔑</span>
          <span>Giriş</span>
        </Link>
      )}
    </nav>
  );
}

function AccountButton({ me }: { me: AuthUser | null | undefined }) {
  const handle = me ? me.handle || me.username : "";
  if (me === undefined || (me && !handle)) {
    // Oturum bilinmeden "Giriş Yap" gösterilirse girişli kullanıcıda yanıp söner.
    return (
      <div className={`${TOOL} pointer-events-none`} aria-hidden="true" data-testid="account-placeholder">
        <span className="w-4 h-4 rounded-full bg-slate-800 animate-pulse shrink-0" />
        <span className="hidden md:inline h-3 w-20 rounded-sm bg-slate-800 animate-pulse" />
      </div>
    );
  }
  if (me === null) {
    return (
      <Link href="/giris" className={TOOL} title="Giriş Yap" aria-label="Giriş yap" data-testid="account-login">
        <span className="shrink-0">🔑</span>
        <span className="hidden md:inline">Giriş Yap</span>
      </Link>
    );
  }

  const handleSwitchUser = async (e: React.MouseEvent) => {
    e.preventDefault();
    e.stopPropagation();
    try {
      await logout();
      localStorage.removeItem("sinopcepte_my_handle");
      localStorage.removeItem("sinopcepte_my_checkin");
    } catch {}
    window.location.href = "/giris";
  };

  return (
    <div className="space-y-1.5">
      <Link href={`/u/${handle}`} className={TOOL} title={`@${handle} — Profilimi Görüntüle`} aria-label={`Profilim, @${handle}`} data-testid="account-profile">
        <span className="shrink-0 text-base leading-none">{avatarEmoji(me.avatar)}</span>
        <span className="hidden md:inline truncate min-w-0 font-bold">@{handle}</span>
      </Link>
      <div className="flex items-center gap-1">
        <Link
          href="/profil"
          className="flex-1 min-w-0 p-1.5 rounded-xl bg-slate-100 hover:bg-slate-200 dark:bg-[#EAF2F5] dark:hover:bg-slate-800 text-slate-700 hover:text-slate-950 dark:text-slate-300 dark:hover:text-white text-[10px] font-bold flex items-center justify-center gap-1 transition border border-slate-200 dark:border-slate-800/80"
          title="Profil Ayarlarını Düzenle"
          aria-label="Ayarlar"
        >
          <span>⚙️</span>
          <span className="hidden md:inline truncate">Ayarlar</span>
        </Link>
        <button
          type="button"
          onClick={handleSwitchUser}
          className="p-1.5 rounded-xl bg-slate-100 hover:bg-rose-100 dark:bg-[#EAF2F5] dark:hover:bg-rose-950/40 text-slate-600 hover:text-rose-600 dark:text-slate-400 dark:hover:text-rose-300 text-[10px] font-bold flex items-center justify-center gap-1 transition border border-slate-200 dark:border-slate-800/80"
          title="Oturumu Kapat ve Farklı Kullanıcıya Geç"
          aria-label="Çıkış yap ve kullanıcı değiştir"
        >
          <span>🚪</span>
          <span className="hidden md:inline">Değiştir</span>
        </button>
      </div>
    </div>
  );
}

/** Sol menüde sade "Yaklaşan Etkinlikler": yalnız etkinlik adı + tarih; tıklayınca detay penceresi. */
function LiveEventsList({ events }: { events: readonly LiveEvent[] }) {
  const [open, setOpen] = useState<LiveEvent | null>(null);
  if (events.length === 0) return null;
  const list = sortEventsNewestFirst(events);
  return (
    <section className="hidden md:block mt-5 pt-4 border-t border-slate-800/80" data-testid="live-events">
      <h2 className="px-2 mb-2 text-[11px] font-bold text-slate-400 flex items-center gap-1.5">
        Yaklaşan Etkinlikler
      </h2>
      <ul className="space-y-0.5">
        {list.map((ev) => (
          <li key={ev.id}>
            <button
              type="button"
              onClick={() => setOpen(ev)}
              className="w-full text-left px-2 py-1.5 rounded-lg hover:bg-slate-900 transition"
            >
              <span className="block text-xs font-semibold text-slate-200 truncate">{ev.title}</span>
              <span className="block text-[10px] font-mono text-slate-500 truncate">
                {ev.date} · {ev.venue}
              </span>
            </button>
          </li>
        ))}
      </ul>
      {open && (
        <Modal onClose={() => setOpen(null)} className="fixed inset-0 z-50 bg-black/70 flex items-center justify-center p-4" aria-label={open.title}>
          <div className="w-full max-w-md relative" onClick={(e) => e.stopPropagation()}>
            <button
              type="button"
              onClick={() => setOpen(null)}
              className="absolute -top-9 right-0 text-slate-300 hover:text-white text-sm"
              aria-label="Kapat"
            >
              ✕ Kapat
            </button>
            <EventCard ev={open} />
          </div>
        </Modal>
      )}
    </section>
  );
}
