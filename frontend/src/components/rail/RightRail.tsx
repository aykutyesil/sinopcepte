import type { Item, LoadState, Pharmacy } from "@/lib/types";
import type { WeatherNow } from "@/lib/weather";
import { SearchBox } from "../SearchBox";
import { WeatherCard } from "./WeatherCard";
import { PharmacyCard } from "./PharmacyCard";
import { TaxiCard } from "./TaxiCard";
import { CourierCard } from "./CourierCard";

// Legacy sağ sabit radar paneli (index.html:224-311), yalnız lg ve üstü.

export function RightRail({
  weather,
  pharmacy,
  pharmacyState,
  items,
  itemsState,
  onOpenTaxiLobby,
  query,
  onQuery,
}: {
  query?: string;
  onQuery?: (q: string) => void;
  weather: WeatherNow | null;
  pharmacy: Pharmacy | null;
  pharmacyState: LoadState;
  items: readonly Item[];
  itemsState: LoadState;
  onOpenTaxiLobby?: () => void;
}) {
  // Parity P10: taksi/kurye listeleri artık HTML'e yazılı değil, item verisinden türetilir.
  const taxis = items.filter((i) => i.category === "taksi");
  const couriers = items.filter((i) => i.category === "tekel");

  return (
    <aside className="hidden lg:block w-80 xl:w-96 2xl:w-[26rem] shrink-0 p-6 space-y-6 sticky top-0 h-screen self-start overflow-y-auto no-scrollbar">
      {onQuery && <SearchBox query={query ?? ""} onQuery={onQuery} />}
      <WeatherCard weather={weather} />
      <PharmacyCard pharmacy={pharmacy} state={pharmacyState} />
      <TaxiCard taxis={taxis} state={itemsState} onOpenTaxiLobby={onOpenTaxiLobby} />
      <CourierCard couriers={couriers} state={itemsState} />
    </aside>
  );
}

