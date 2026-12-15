"use client";

import type { LiveEvent, LoadState, Pharmacy } from "@/lib/types";
import type { WeatherNow } from "@/lib/weather";
import { CityNowStrip } from "./rail/CityNow";
import { SearchBox } from "./SearchBox";

/** Şehir kutusu (hava, eczane, etkinlik) yalnız mekan ve akışta anlamlı. */
export const CITY_TABS: ReadonlySet<MainTab> = new Set<MainTab>(["mekan", "sosyal"]);

export type MainTab = "mekan" | "sosyal" | "oyunlar" | "ilanlar" | "kampus" | "taksi" | "dolmus" | "isler";

export const MAIN_TABS: { key: MainTab; label: string }[] = [
  { key: "mekan", label: "Mekanlar" },
  { key: "sosyal", label: "Sosyal & İtiraf" },
  { key: "oyunlar", label: "Oyun Masaları" },
  { key: "ilanlar", label: "2. El İlanlar" },
  { key: "kampus", label: "SNÜ Notlar" },
  { key: "taksi", label: "Ortak Taksi" },
  { key: "dolmus", label: "Dolmuş Saatleri" },
  { key: "isler", label: "İş & Usta" },
];

const PAGE_TITLES: Record<MainTab, string> = {
  mekan: "Mekanlar",
  sosyal: "Akış",
  oyunlar: "Okey Masaları",
  ilanlar: "2. El İlanlar",
  kampus: "SNÜ Notlar",
  taksi: "Ortak Taksi",
  dolmus: "Dolmuş Saatleri",
  isler: "İş & Usta",
};

export function FeedHeader({
  query,
  onQuery,
  weather,
  pharmacy,
  events = [],
  activeTab,
}: {
  query: string;
  onQuery: (q: string) => void;
  weather: WeatherNow | null;
  pharmacy: Pharmacy | null;
  events?: readonly LiveEvent[];
  activeTab?: MainTab;
  /** Eski çağrılarla uyum için; kullanılmıyor (bildirim yalnız menüde). */
  pharmacyState?: LoadState;
  onOpenNotifications?: () => void;
  onTabChange?: (tab: MainTab) => void;
}) {
  const tab = activeTab ?? "mekan";
  return (
    <div className="sticky top-0 z-20 -mx-2.5 xs:-mx-3 sm:-mx-6 mb-4 border-b border-[#D6E4EA] bg-[#F4F8FA]/95 px-2.5 xs:px-3 sm:px-6 pb-3 pt-1 backdrop-blur">
      <h1 className="mb-2.5 font-display text-xl font-bold tracking-tight text-[#0B3A4A]">{PAGE_TITLES[tab]}</h1>
      {/* Dolmuş ve kampüsün kendi durak/ders araması var; ikinci kutu gösterilmez. */}
      {tab !== "dolmus" && tab !== "kampus" && (
        // Sağ sütunu olan sekmelerde (mekan, akış) büyük ekranda arama sağ sütunda.
        <div className={CITY_TABS.has(tab) ? "lg:hidden" : undefined}>
          <SearchBox query={query} onQuery={onQuery} placeholder={SEARCH_HINTS[tab]} />
        </div>
      )}
      {CITY_TABS.has(tab) && <CityNowStrip weather={weather} pharmacy={pharmacy} events={events} />}
    </div>
  );
}

const SEARCH_HINTS: Record<MainTab, string> = {
  mekan: "Mekan veya etkinlik ara",
  sosyal: "Akışta ara",
  oyunlar: "Masa ara",
  ilanlar: "İlan ara",
  kampus: "Ders notu ara",
  taksi: "Güzergâh ara",
  dolmus: "Durak ara",
  isler: "İş ilanı ara",
};
