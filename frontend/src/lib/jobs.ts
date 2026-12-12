// İş ilanları, "... arıyorum" ve "hizmet veriyorum" (usta) ilanları. Backend: /api/jobs

export type JobKind = "is_ilani" | "ariyorum" | "hizmet";

export type JobCategory =
  | "tesisat" | "elektrik" | "temizlik" | "tadilat" | "nakliye" | "elektronik"
  | "ozel_ders" | "garson_servis" | "satis_magaza" | "bakim_bakici" | "diger";

export interface JobListing {
  id: string;
  kind: JobKind;
  category: JobCategory;
  title: string;
  description: string | null;
  location: string;
  budget: string | null;
  contactPhone: string | null;
  authorHandle: string;
  authorAvatar: string;
  status: "open" | "closed";
  mine: boolean;
  createdAt: string;
}

export interface CreateJobPayload {
  kind: JobKind;
  category: JobCategory;
  title: string;
  description?: string;
  location?: string;
  budget?: string;
  contactPhone?: string;
}

export const JOB_KINDS: Record<JobKind, { label: string; short: string; icon: string; hint: string; titlePlaceholder: string }> = {
  ariyorum: {
    label: "Arıyorum",
    short: "Arıyor",
    icon: "🔎",
    hint: "Usta, tamirci, temizlikçi... ihtiyacını yaz, bilen ulaşsın.",
    titlePlaceholder: "Örn: Su tesisatçısı arıyorum, banyoda kaçak var",
  },
  hizmet: {
    label: "Hizmet Veriyorum",
    short: "Usta",
    icon: "🛠️",
    hint: "Ustaysan ya da hizmet veriyorsan kendini tanıt, numaranı bırak.",
    titlePlaceholder: "Örn: Su tesisatçısıyım, 7/24 arıza ve kaçak tamiri",
  },
  is_ilani: {
    label: "İş İlanı",
    short: "İş İlanı",
    icon: "💼",
    hint: "Eleman mı arıyorsun? Pozisyonu ve ücreti yaz.",
    titlePlaceholder: "Örn: Kafeye hafta sonu garson aranıyor",
  },
};

export const JOB_CATEGORIES: Record<JobCategory, { label: string; icon: string }> = {
  tesisat: { label: "Su Tesisatı", icon: "🚰" },
  elektrik: { label: "Elektrik", icon: "⚡" },
  temizlik: { label: "Temizlik", icon: "🧽" },
  tadilat: { label: "Boya & Tadilat", icon: "🎨" },
  nakliye: { label: "Nakliye", icon: "🚚" },
  elektronik: { label: "Elektronik Tamir", icon: "🔌" },
  ozel_ders: { label: "Özel Ders", icon: "📚" },
  garson_servis: { label: "Garson & Servis", icon: "🍽️" },
  satis_magaza: { label: "Satış & Mağaza", icon: "🛍️" },
  bakim_bakici: { label: "Bakıcı", icon: "🤝" },
  diger: { label: "Diğer", icon: "📌" },
};

/** Türk numarasını wa.me biçimine çevirir (0532... → 90532...). Geçersizse null. */
export function waNumber(phone: string | null | undefined): string | null {
  if (!phone) return null;
  let d = phone.replace(/\D/g, "");
  if (d.startsWith("0")) d = "90" + d.slice(1);
  else if (d.length === 10) d = "90" + d;
  return d.length >= 11 && d.length <= 13 ? d : null;
}

/** "5 dk önce", "3 sa önce", "2 gün önce" */
export function timeAgo(iso: string, now: number = Date.now()): string {
  const diff = Math.max(0, now - new Date(iso).getTime()) / 60000;
  if (diff < 1) return "az önce";
  if (diff < 60) return `${Math.floor(diff)} dk önce`;
  if (diff < 60 * 24) return `${Math.floor(diff / 60)} sa önce`;
  return `${Math.floor(diff / (60 * 24))} gün önce`;
}

function readCookie(name: string): string | null {
  if (typeof document === "undefined") return null;
  for (const part of document.cookie.split(";")) {
    const c = part.trim();
    if (c.startsWith(name + "=")) return decodeURIComponent(c.slice(name.length + 1));
  }
  return null;
}

export async function csrfHeaders(json: boolean): Promise<Record<string, string>> {
  let token = readCookie("XSRF-TOKEN");
  if (!token) {
    await fetch("/api/auth/csrf", { credentials: "same-origin", cache: "no-store" });
    token = readCookie("XSRF-TOKEN");
  }
  const h: Record<string, string> = { Accept: "application/json" };
  if (token) h["X-XSRF-TOKEN"] = token;
  if (json) h["Content-Type"] = "application/json";
  return h;
}

export async function errorMessage(res: Response, fallback: string): Promise<string> {
  if (res.status === 401) return "Bu işlem için giriş yapmalısın.";
  const body = (await res.json().catch(() => ({}))) as { error?: string; message?: string };
  return body.error || body.message || fallback;
}

export async function fetchJobs(params?: { kind?: JobKind; category?: JobCategory; q?: string }): Promise<JobListing[]> {
  const query = new URLSearchParams();
  if (params?.kind) query.set("kind", params.kind);
  if (params?.category) query.set("category", params.category);
  if (params?.q) query.set("q", params.q);
  const res = await fetch(`/api/jobs?${query.toString()}`, {
    credentials: "same-origin",
    cache: "no-store",
    headers: { Accept: "application/json" },
  });
  if (!res.ok) throw new Error(`İlanlar alınamadı (${res.status})`);
  return (await res.json()) as JobListing[];
}

export async function createJob(payload: CreateJobPayload): Promise<JobListing> {
  const res = await fetch("/api/jobs", {
    method: "POST",
    credentials: "same-origin",
    headers: await csrfHeaders(true),
    body: JSON.stringify(payload),
  });
  if (!res.ok) throw new Error(await errorMessage(res, "İlan yayınlanamadı."));
  return (await res.json()) as JobListing;
}

export async function closeJob(id: string): Promise<JobListing> {
  const res = await fetch(`/api/jobs/${encodeURIComponent(id)}/close`, {
    method: "POST",
    credentials: "same-origin",
    headers: await csrfHeaders(false),
  });
  if (!res.ok) throw new Error(await errorMessage(res, "İlan kapatılamadı."));
  return (await res.json()) as JobListing;
}
