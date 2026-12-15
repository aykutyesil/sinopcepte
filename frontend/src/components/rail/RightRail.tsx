import { SearchBox } from "../SearchBox";
import { TrendsCard } from "./TrendsCard";
import type { Item, LiveEvent, LoadState, Pharmacy } from "@/lib/types";
import type { WeatherNow } from "@/lib/weather";
import { CityNowCard } from "./CityNow";

// Sağ sütun (yalnız lg ve üstü): tek kompakt "Şu an Sinop'ta" kutusu.
// Taksi durakları ve gece tekelleri mekan listesinde kategori olarak duruyor; burada tekrar edilmez.

export function RightRail({
  weather,
  pharmacy,
  events = [],
  query = "",
  onQuery,
  social = false,
}: {
  weather: WeatherNow | null;
  pharmacy: Pharmacy | null;
  events?: readonly LiveEvent[];
  /** Eski çağrılarla uyum için; kullanılmıyor. */
  pharmacyState?: LoadState;
  items?: readonly Item[];
  itemsState?: LoadState;
  onOpenTaxiLobby?: () => void;
  query?: string;
  onQuery?: (q: string) => void;
  /** Akış sekmesi: aramayı ve gündemi sağ sütunda göster. */
  social?: boolean;
}) {
  return (
    <aside className="hidden lg:block w-72 xl:w-80 shrink-0 p-5 sticky top-0 h-screen self-start overflow-y-auto no-scrollbar">
      {social && onQuery ? (
        <div className="space-y-4">
          <SearchBox query={query} onQuery={onQuery} placeholder="Akışta ara" />
          <TrendsCard onPick={onQuery} active={query} />
          <CityNowCard weather={weather} pharmacy={pharmacy} events={events} />
        </div>
      ) : (
        <CityNowCard weather={weather} pharmacy={pharmacy} events={events} />
      )}
    </aside>
  );
}
