// Rehber kategorileri: insanın aklındaki soruya göre ("nerede kahvaltı yapılır?").
// Anahtarlar backend Categories.java ile aynı. Renkler haritadaki pinler ve kart şeritleri için.

import type { Item } from "./types";

export type PlaceCategory =
  | "kahvalti"
  | "yemek"
  | "kahve"
  | "mekan"
  | "cocuk"
  | "plaj"
  | "gezi"
  | "eczane"
  | "tekel"
  | "taksi"
  | "cicek";

export const PLACE_CATEGORIES: readonly { key: PlaceCategory; label: string; short: string; icon: string; color: string }[] = [
  { key: "kahvalti", label: "Kahvaltı", short: "Kahvaltı", icon: "🍳", color: "#E39A22" },
  { key: "yemek", label: "Yemek", short: "Yemek", icon: "🍽️", color: "#C8352B" },
  { key: "kahve", label: "Kahve ve tatlı", short: "Kahve", icon: "☕", color: "#8A5A3B" },
  { key: "mekan", label: "Akşam mekanları", short: "Akşam", icon: "🍸", color: "#6D3FA8" },
  { key: "cocuk", label: "Park ve çocuk", short: "Park", icon: "🛝", color: "#2A8C6E" },
  { key: "plaj", label: "Plaj", short: "Plaj", icon: "🏖️", color: "#1F7FB8" },
  { key: "gezi", label: "Gezilecek yerler", short: "Gezi", icon: "🏰", color: "#0B3A4A" },
  { key: "eczane", label: "Eczane", short: "Eczane", icon: "💊", color: "#D6336C" },
  { key: "tekel", label: "Gece tekel", short: "Tekel", icon: "🛒", color: "#5E7E8B" },
  { key: "taksi", label: "Taksi", short: "Taksi", icon: "🚕", color: "#B8860B" },
  { key: "cicek", label: "Çiçekçi", short: "Çiçek", icon: "💐", color: "#B0478A" },
];

const BY_KEY = new Map(PLACE_CATEGORIES.map((c) => [c.key, c]));

export function categoryLabel(cat: string): string {
  return BY_KEY.get(cat as PlaceCategory)?.label ?? cat;
}

/** Kart üstündeki etiket için kısa ad (telefonda kesilmesin). */
export function categoryShort(cat: string): string {
  return BY_KEY.get(cat as PlaceCategory)?.short ?? cat;
}

export function categoryIcon(cat: string): string {
  return BY_KEY.get(cat as PlaceCategory)?.icon ?? "📍";
}

export function categoryColor(cat: string): string {
  return BY_KEY.get(cat as PlaceCategory)?.color ?? "#45636F";
}

/** OpenStreetMap'ten gelen kayıt mı? Bunların fotoğrafı yok; stok fotoğraf gösterilmez. */
export function isOsmPlace(item: Item): boolean {
  return item.id.startsWith("osm-");
}

export function hasLocation(item: Item): item is Item & { lat: number; lng: number } {
  return typeof item.lat === "number" && typeof item.lng === "number";
}
