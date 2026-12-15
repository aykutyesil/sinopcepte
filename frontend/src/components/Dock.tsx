"use client";

import Link from "next/link";
import { BrandMark } from "./BrandMark";
import { Icon, type IconName } from "./icons";
import type { AuthUser, FeedFilter, LiveEvent } from "@/lib/types";
import { isAdmin as hasAdminRole, logout } from "@/lib/client-api";
import { useSecretClick } from "@/hooks/useSecretClick";
import { useNotifications } from "@/hooks/useNotifications";
import { useFeatures } from "@/hooks/useFeatures";
import { FILTER_FEATURE, isOn } from "@/lib/features";

// Sol menü (masaüstü) ve alt sekme çubuğu (telefon). Bildirimler yalnız burada; başka yerde zil yok.

const NAV: { filter: FeedFilter; icon: IconName; label: string; short: string }[] = [
  { filter: "mekan", icon: "venue", label: "Mekanlar", short: "Mekanlar" },
  { filter: "itiraf", icon: "feed", label: "Akış", short: "Akış" },
  { filter: "okeye4", icon: "okey", label: "Okey masaları", short: "Okey" },
  { filter: "ilan", icon: "tag", label: "2. el pazarı", short: "Pazar" },
  { filter: "kampus", icon: "campus", label: "SNÜ notları", short: "Kampüs" },
  { filter: "taksi", icon: "taxi", label: "Ortak taksi", short: "Taksi" },
  { filter: "dolmus", icon: "bus", label: "Dolmuş saatleri", short: "Dolmuş" },
  { filter: "isler", icon: "briefcase", label: "İş ilanları", short: "İşler" },
];

const ROW =
  "w-full min-w-0 flex items-center justify-center md:justify-start gap-3 rounded-xl px-2.5 py-2.5 text-sm transition";
const ROW_ON = `${ROW} bg-[#0B3A4A] font-semibold text-[#fff]`;
const ROW_OFF = `${ROW} font-medium text-[#45636F] hover:bg-[#E8F0F3] hover:text-[#0B3A4A]`;

export function Dock({
  filter,
  onFilter,
  onSecretTrigger,
  onOpenNotifications,
  me,
}: {
  /** Geriye uyumluluk: etkinlikler artık sağ sütunda. */
  events?: readonly LiveEvent[];
  /** null: hiçbir sekme seçili değil (profil gibi sekme dışı sayfalar). */
  filter: FeedFilter | null;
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
  const items = NAV.filter((n) => isOn(features, FILTER_FEATURE[n.filter]));

  return (
    <>
      <MobileTabBar
        items={items}
        filter={filter}
        onFilter={onFilter}
        onOpenNotifications={onOpenNotifications}
        unreadCount={unreadCount}
        me={me}
      />
      <aside className="hidden sm:flex w-20 md:w-56 shrink-0 flex-col justify-between border-r border-[#D6E4EA] bg-[#F4F8FA] p-3 md:p-4 sticky top-0 h-screen self-start overflow-y-auto no-scrollbar z-30">
        <div>
          <button
            type="button"
            className="mb-6 flex w-full items-center justify-center md:justify-start gap-2.5 rounded-xl px-1 select-none"
            onClick={onLogoClick}
            aria-label="SinopCepte"
            data-testid="secret-logo"
          >
            <BrandMark size={40} className="h-10 w-10 shrink-0" />
            <span className="hidden md:block text-left leading-tight">
              <span className="block font-display text-lg font-black tracking-tight text-[#0B3A4A]">
                Sinop<span className="text-[#B02E25]">Cepte</span>
              </span>
              <span className="block text-xs text-[#45636F]">Sinop şehir rehberi</span>
            </span>
          </button>

          <nav aria-label="Ana menü" className="space-y-1">
            {items.map((n) => {
              const active = filter === n.filter;
              return (
                <button
                  key={n.filter}
                  type="button"
                  onClick={() => onFilter(n.filter)}
                  className={active ? ROW_ON : ROW_OFF}
                  aria-label={n.label}
                  aria-current={active ? "page" : undefined}
                  title={n.label}
                >
                  <Icon name={n.icon} className="h-5 w-5 shrink-0" />
                  <span className="hidden md:inline truncate">{n.label}</span>
                </button>
              );
            })}
            <button
              type="button"
              onClick={onOpenNotifications}
              className={ROW_OFF}
              aria-label={unreadCount > 0 ? `Bildirimler, ${unreadCount} yeni` : "Bildirimler"}
              title="Bildirimler"
            >
              <span className="relative shrink-0">
                <Icon name="bell" className="h-5 w-5" />
                {unreadCount > 0 && (
                  <span className="md:hidden absolute -right-1 -top-1 h-2.5 w-2.5 rounded-full bg-[#B02E25]" />
                )}
              </span>
              <span className="hidden md:inline truncate">Bildirimler</span>
              {unreadCount > 0 && (
                <span className="hidden md:inline ml-auto rounded-full bg-[#B02E25] px-2 py-0.5 text-xs font-bold text-[#fff]">
                  {unreadCount}
                </span>
              )}
            </button>
            {isAdmin && (
              <button type="button" onClick={onSecretTrigger} className={ROW_OFF} aria-label="Yönetim paneli" title="Yönetim paneli">
                <Icon name="shield" className="h-5 w-5 shrink-0" />
                <span className="hidden md:inline truncate">Yönetim paneli</span>
              </button>
            )}
          </nav>
        </div>

        <div className="border-t border-[#D6E4EA] pt-3">
          <AccountButtons me={me} />
        </div>
      </aside>
    </>
  );
}

async function signOut() {
  try {
    await logout();
    localStorage.removeItem("sinopcepte_my_handle");
    localStorage.removeItem("sinopcepte_my_checkin");
  } catch {}
  window.location.href = "/giris";
}

function AccountButtons({ me }: { me: AuthUser | null | undefined }) {
  const handle = me ? me.handle || me.username : "";
  if (me === undefined || (me && !handle)) {
    // Oturum bilinmeden "Giriş yap" gösterilirse girişli kullanıcıda yanıp söner.
    return <div className="h-10 rounded-xl bg-[#E8F0F3] animate-pulse" aria-hidden="true" data-testid="account-placeholder" />;
  }
  if (me === null) {
    return (
      <Link href="/giris" className={ROW_OFF} aria-label="Giriş yap" data-testid="account-login">
        <Icon name="login" className="h-5 w-5 shrink-0" />
        <span className="hidden md:inline">Giriş yap</span>
      </Link>
    );
  }
  return (
    <div className="space-y-1">
      <Link href={`/u/${handle}`} className={ROW_OFF} aria-label={`Profilim, @${handle}`} data-testid="account-profile">
        <Icon name="user" className="h-5 w-5 shrink-0" />
        <span className="hidden md:inline truncate">@{handle}</span>
      </Link>
      <Link href="/profil" className={ROW_OFF} aria-label="Ayarlar">
        <Icon name="settings" className="h-5 w-5 shrink-0" />
        <span className="hidden md:inline">Ayarlar</span>
      </Link>
      <button type="button" onClick={signOut} className={ROW_OFF} aria-label="Çıkış yap">
        <Icon name="logout" className="h-5 w-5 shrink-0" />
        <span className="hidden md:inline">Çıkış</span>
      </button>
    </div>
  );
}

/** Telefonda alt sekme çubuğu: ikon + yazı. Sol menü telefonda gizli. */
function MobileTabBar({
  items,
  filter,
  onFilter,
  onOpenNotifications,
  unreadCount,
  me,
}: {
  items: typeof NAV;
  /** null: hiçbir sekme seçili değil (profil gibi sekme dışı sayfalar). */
  filter: FeedFilter | null;
  onFilter: (f: FeedFilter) => void;
  onOpenNotifications?: () => void;
  unreadCount: number;
  me: AuthUser | null | undefined;
}) {
  const handle = me ? me.handle || me.username : "";
  const cell = "flex min-w-[64px] flex-1 flex-col items-center justify-center gap-1 px-1 pt-2 pb-1.5 text-xs font-medium leading-none";
  const on = `${cell} text-[#0B3A4A] font-semibold`;
  const off = `${cell} text-[#45636F]`;
  return (
    <nav
      aria-label="Ana menü"
      className="sm:hidden fixed inset-x-0 bottom-0 z-40 flex overflow-x-auto no-scrollbar border-t border-[#D6E4EA] bg-[#FFFFFF] pb-[env(safe-area-inset-bottom)]"
    >
      {items.map((n) => {
        const active = filter === n.filter;
        return (
          <button
            key={n.filter}
            type="button"
            onClick={() => onFilter(n.filter)}
            aria-current={active ? "page" : undefined}
            className={active ? on : off}
          >
            <Icon name={n.icon} className="h-6 w-6" />
            <span>{n.short}</span>
          </button>
        );
      })}
      <button
        type="button"
        onClick={onOpenNotifications}
        aria-label={unreadCount > 0 ? `Bildirimler, ${unreadCount} yeni` : "Bildirimler"}
        className={`${off} relative`}
      >
        <span className="relative">
          <Icon name="bell" className="h-6 w-6" />
          {unreadCount > 0 && (
            <span aria-hidden="true" className="absolute -right-2 -top-1 rounded-full bg-[#B02E25] px-1.5 text-xs font-bold leading-4 text-[#fff]">
              {unreadCount}
            </span>
          )}
        </span>
        <span>Bildirim</span>
      </button>
      <Link href={handle ? `/u/${handle}` : "/giris"} className={off}>
        <Icon name={handle ? "user" : "login"} className="h-6 w-6" />
        <span>{handle ? "Profil" : "Giriş"}</span>
      </Link>
    </nav>
  );
}
