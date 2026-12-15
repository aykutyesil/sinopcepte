// Görsel yükleme: önce tarayıcıda küçült/sıkıştır (en uzun kenar 900px, WebP), sonra /api/images'a ham bayt gönder.
import { csrfHeaders, errorMessage } from "./jobs";

export const IMAGE_MAX_BYTES = 400 * 1024;
const MAX_EDGE = 900;

export async function compressImage(file: File): Promise<Blob> {
  if (!file.type.startsWith("image/")) throw new Error("Lütfen bir görsel seç.");
  const bmp = await createImageBitmap(file).catch(() => {
    throw new Error("Görsel açılamadı.");
  });
  const scale = Math.min(1, MAX_EDGE / Math.max(bmp.width, bmp.height));
  const canvas = document.createElement("canvas");
  canvas.width = Math.round(bmp.width * scale);
  canvas.height = Math.round(bmp.height * scale);
  canvas.getContext("2d")!.drawImage(bmp, 0, 0, canvas.width, canvas.height);
  bmp.close();
  for (const q of [0.82, 0.7, 0.55, 0.4]) {
    const blob = await new Promise<Blob | null>((r) => canvas.toBlob(r, "image/webp", q));
    // WebP desteklemeyen tarayıcı PNG döndürür; o zaman JPEG'e geç.
    const out = blob && blob.type === "image/webp" ? blob : await new Promise<Blob | null>((r) => canvas.toBlob(r, "image/jpeg", q));
    if (out && out.size <= IMAGE_MAX_BYTES) return out;
  }
  throw new Error("Görsel küçültülemedi, daha küçük bir görsel dene.");
}

export async function uploadImage(file: File): Promise<string> {
  const blob = await compressImage(file);
  const res = await fetch("/api/images", {
    method: "POST",
    credentials: "same-origin",
    headers: { ...(await csrfHeaders(false)), "Content-Type": blob.type },
    body: blob,
  });
  if (!res.ok) throw new Error(await errorMessage(res, "Görsel yüklenemedi."));
  return ((await res.json()) as { url: string }).url;
}
