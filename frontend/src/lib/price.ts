/** Menü fiyatı: "450" → "450 ₺", "450 TL"/"₺450" → "450 ₺", "1250.5" → "1.250,50 ₺". Sayı değilse olduğu gibi. */
export function formatPrice(raw: string | number | null | undefined): string {
  if (raw === null || raw === undefined) return "";
  const s = String(raw).trim();
  if (!s) return "";
  const bare = s.replace(/₺|\bTL\b|\btl\b/g, "").trim();
  // Türkçe yazım: nokta binlik, virgül kuruş. "1.250,50" ve "1250.5" ikisi de sayı.
  const normalized = /,\d{1,2}$/.test(bare) ? bare.replace(/\./g, "").replace(",", ".") : bare.replace(/(?<=\d)\.(?=\d{3}(\D|$))/g, "");
  if (!/^\d+(\.\d{1,2})?$/.test(normalized)) return s;
  const n = Number(normalized);
  const hasKurus = !Number.isInteger(n);
  return `${n.toLocaleString("tr-TR", { minimumFractionDigits: hasKurus ? 2 : 0, maximumFractionDigits: 2 })} ₺`;
}
