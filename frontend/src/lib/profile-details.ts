/** Profil ayrıntıları (okul, bölüm, listeler) ve profil doluluk yüzdesi. Kurallar backend `ProfileDetails` ile aynı. */
export const DETAIL_MAX_ITEMS = 8;
export const DETAIL_MAX_ITEM_LENGTH = 30;
export const DETAIL_MAX_TEXT = 80;

export interface ProfileDetailsShape {
  bio?: string | null;
  instagram?: string | null;
  school?: string | null;
  department?: string | null;
  hobbies?: string[] | null;
  interests?: string[] | null;
  likes?: string[] | null;
}

/** Doluluğa sayılan alanlar, profilde eksik alanı söylerken kullanılan adlarıyla. */
export const COMPLETION_FIELDS: { key: keyof ProfileDetailsShape; label: string }[] = [
  { key: "bio", label: "Biyografi" },
  { key: "school", label: "Okul" },
  { key: "department", label: "Bölüm" },
  { key: "hobbies", label: "Hobiler" },
  { key: "interests", label: "İlgi alanları" },
  { key: "likes", label: "Sevdiklerin" },
  { key: "instagram", label: "Instagram" },
];

function filled(v: unknown): boolean {
  if (Array.isArray(v)) return v.length > 0;
  return typeof v === "string" && v.trim().length > 0;
}

/** 0–100 arası tam sayı ve eksik alanların adları. */
export function profileCompletion(p: ProfileDetailsShape): { percent: number; missing: string[] } {
  const missing = COMPLETION_FIELDS.filter((f) => !filled(p[f.key])).map((f) => f.label);
  const done = COMPLETION_FIELDS.length - missing.length;
  return { percent: Math.round((done / COMPLETION_FIELDS.length) * 100), missing };
}

/** Kullanıcının yazdığı maddeyi listeye ekler: trim, tekrar yok (büyük/küçük harf duyarsız), sınır aşılmaz. */
export function addDetailItem(list: string[], raw: string): string[] {
  const t = raw.trim().replace(/\s+/g, " ").slice(0, DETAIL_MAX_ITEM_LENGTH);
  if (!t || list.length >= DETAIL_MAX_ITEMS) return list;
  const key = t.toLocaleLowerCase("tr-TR");
  if (list.some((x) => x.toLocaleLowerCase("tr-TR") === key)) return list;
  return [...list, t];
}
