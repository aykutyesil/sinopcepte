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

/** Sekme sayfalarının başlık ve açıklamaları (sayfa metadata'sı ve sayfa içi geçişte document.title). */
export const TAB_META: Record<MainTab, { title: string; description: string }> = {
  mekan: { title: "SinopCepte | Sinop Şehir Rehberi", description: "Sinop'ta mekanlar, nöbetçi eczane, dolmuş saatleri ve şehirde olan biten." },
  sosyal: { title: "Sosyal akış ve itiraflar | SinopCepte", description: "Sinop'ta neler konuşuluyor: sosyal akış ve anonim itiraflar." },
  oyunlar: { title: "Okeye 4. aranıyor | SinopCepte", description: "Sinop'ta okey masasına eksik oyuncu bul ya da masana oyuncu çağır." },
  ilanlar: { title: "2. el ve al-sat ilanları | SinopCepte", description: "Sinop'ta ikinci el eşya, kitap ve daha fazlası için ilanlar." },
  kampus: { title: "SNÜ ders notları | SinopCepte", description: "Sinop Üniversitesi ders notları ve kampüs paylaşımları." },
  taksi: { title: "Ortak taksi | SinopCepte", description: "Sinop'ta aynı yöne gidenlerle taksiyi paylaş, ücreti böl." },
  dolmus: { title: "Dolmuş saatleri | SinopCepte", description: "Sinop dolmuş hatları ve kalkış saatleri." },
  isler: { title: "İş ilanları ve ustalar | SinopCepte", description: "Sinop'ta iş ilanları, part-time işler ve usta arayanlar." },
};
