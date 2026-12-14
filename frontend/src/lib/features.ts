// Özellik bayrakları (kademeli açılış). Backend: GET /api/features, PUT /api/admin/features/{key}.
// Hiçbir özellik silinmez; kapalı olanlar UI'da gizlenir, API'leri 404 döner.

import type { FeedFilter } from "./types";

export type FeatureKey = "checkin" | "okeye4" | "taxi" | "campus" | "jobs" | "marketplace" | "confession" | "business";
export type FeatureFlags = Partial<Record<FeatureKey, boolean>>;

export const FEATURE_LABELS: Record<FeatureKey, string> = {
  checkin: "📍 Mekan check-in",
  okeye4: "🀄 Okeye 4. masaları",
  taxi: "🚕 Ortak taksi",
  campus: "🎓 SNÜ notları",
  jobs: "💼 İş ilanları & usta",
  marketplace: "🏷️ 2. el & al-sat",
  confession: "🤫 Sosyal akış & itiraf",
  business: "🏪 İşletmeler için (başvuru)",
};

/** Sekme/filtre → bayrak. Listede olmayanlar (mekan, dolmuş, keşfet) her zaman açık. */
export const FILTER_FEATURE: Partial<Record<FeedFilter, FeatureKey>> = {
  itiraf: "confession",
  okeye4: "okeye4",
  ilan: "marketplace",
  kampus: "campus",
  taksi: "taxi",
  isler: "jobs",
};

export const TAB_FEATURE: Partial<Record<string, FeatureKey>> = {
  sosyal: "confession",
  oyunlar: "okeye4",
  ilanlar: "marketplace",
  kampus: "campus",
  taksi: "taxi",
  isler: "jobs",
};

/** Bilinmeyen/yüklenmemiş bayrak kapalı sayılır (lansman güvenli varsayılanı). */
export function isOn(flags: FeatureFlags, key: FeatureKey | undefined): boolean {
  return key === undefined || flags[key] === true;
}

export async function fetchFeatures(): Promise<FeatureFlags> {
  const res = await fetch("/api/features", { credentials: "same-origin", cache: "no-store" });
  if (!res.ok) throw new Error(`GET /api/features: ${res.status}`);
  return (await res.json()) as FeatureFlags;
}
