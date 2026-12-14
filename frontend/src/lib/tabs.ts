// Ana sekmelerin adresleri. Her sekme gerçek bir sayfa: link paylaşılır, geri tuşu ve yenileme çalışır.
import type { MainTab } from "@/components/FeedHeader";
import type { FeedFilter } from "./types";

export const TAB_PATHS: Record<MainTab, string> = {
  mekan: "/",
  sosyal: "/sosyal",
  oyunlar: "/okey",
  ilanlar: "/ilanlar",
  kampus: "/kampus",
  taksi: "/taksi",
  dolmus: "/dolmus",
  isler: "/isler",
};

export function tabForPath(pathname: string | null): MainTab {
  const p = (pathname ?? "/").replace(/\/+$/, "") || "/";
  const hit = (Object.entries(TAB_PATHS) as [MainTab, string][]).find(([, path]) => path === p);
  return hit ? hit[0] : "mekan";
}

/** Sekmeye girince seçili gelen akış filtresi. */
export const TAB_DEFAULT_FILTER: Record<MainTab, FeedFilter> = {
  mekan: "mekan",
  sosyal: "itiraf",
  oyunlar: "okeye4",
  ilanlar: "ilan",
  kampus: "kampus",
  taksi: "taksi",
  dolmus: "dolmus",
  isler: "isler",
};

/** Dock'taki filtre hangi sekmeye ait (listede olmayanlar mekan sekmesinde süzülür). */
export function tabForFilter(f: FeedFilter): MainTab {
  const hit = (Object.entries(TAB_DEFAULT_FILTER) as [MainTab, FeedFilter][]).find(([, v]) => v === f);
  return hit ? hit[0] : "mekan";
}

/** Sekme sayfalarının başlıkları (app/<sekme>/page.tsx metadata ile aynı). */
export const TAB_TITLES: Record<MainTab, string> = {
  mekan: "SinopCepte | Sinop Şehir Rehberi",
  sosyal: "Sosyal akış ve itiraflar | SinopCepte",
  oyunlar: "Okeye 4. aranıyor | SinopCepte",
  ilanlar: "2. el ve al-sat ilanları | SinopCepte",
  kampus: "SNÜ ders notları | SinopCepte",
  taksi: "Ortak taksi | SinopCepte",
  dolmus: "Dolmuş saatleri | SinopCepte",
  isler: "İş ilanları ve ustalar | SinopCepte",
};
