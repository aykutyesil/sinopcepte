"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { useSearchParams } from "next/navigation";
import { useFeatures } from "@/hooks/useFeatures";
import { ApiError, submitBusinessLead, type BusinessService } from "@/lib/client-api";
import type { Item } from "@/lib/types";

const SERVICES: { value: BusinessService; title: string; body: string }[] = [
  {
    value: "sinopcepte",
    title: "SinopCepte'de öne çık",
    body: "Haritada belirgin pin, kategoride üst sıra, fotoğraf ve menüyle zengin mekan kartı.",
  },
  {
    value: "google",
    title: "Google Haritalar kaydı",
    body: "İşletme profilini açıyoruz; konum, saat, fotoğraf ve menüyü giriyoruz. Doğrulamayı birlikte yapıyoruz, profil senin hesabında kalıyor.",
  },
  {
    value: "paket",
    title: "İkisi birden, aylık bakım",
    body: "Saat ve menü güncellemesi, yorumlara cevap, ayda bir kaç kişinin aradığı ve yol tarifi aldığı raporu.",
  },
];

const input =
  "w-full rounded-xl border border-[#D6E4EA] bg-[#FFFFFF] px-3 py-2.5 text-sm text-[#0B3A4A] placeholder:text-[#8AA3AD] focus:border-[#0B3A4A] focus:outline-none focus:ring-2 focus:ring-[#0B3A4A]/15";

export function BusinessPage() {
  const features = useFeatures();
  const params = useSearchParams();
  const itemId = params.get("mekan") ?? "";

  const [venueName, setVenueName] = useState("");
  const [contactName, setContactName] = useState("");
  const [phone, setPhone] = useState("");
  const [service, setService] = useState<BusinessService>("paket");
  const [note, setNote] = useState("");
  const [state, setState] = useState<"idle" | "sending" | "sent">("idle");
  const [error, setError] = useState<string | null>(null);

  // Mekan sayfasından gelindiyse adı doldur (kullanıcı değiştirebilir).
  useEffect(() => {
    if (!itemId) return;
    let alive = true;
    fetch("/api/items", { cache: "no-store" })
      .then((r) => (r.ok ? (r.json() as Promise<Item[]>) : []))
      .then((items) => {
        const hit = items.find((i) => i.id === itemId);
        if (alive && hit) setVenueName((cur) => cur || hit.title);
      })
      .catch(() => {});
    return () => {
      alive = false;
    };
  }, [itemId]);

  if (features.business !== true) {
    return (
      <main className="mx-auto max-w-xl px-5 py-20 text-center">
        <p className="text-sm text-[#45636F]">Bu sayfa henüz açık değil.</p>
        <Link href="/" className="mt-3 inline-block text-sm font-semibold text-[#0B3A4A] hover:underline">
          Ana sayfaya dön
        </Link>
      </main>
    );
  }

  const send = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    setState("sending");
    try {
      await submitBusinessLead({ venueName, contactName, phone, service, itemId: itemId || undefined, note });
      setState("sent");
    } catch (err) {
      setState("idle");
      if (err instanceof ApiError && err.status === 429) {
        setError("Çok fazla başvuru gönderildi. Biraz sonra tekrar dene.");
      } else if (err instanceof ApiError && err.body && typeof err.body === "object" && "message" in err.body) {
        setError(String((err.body as { message: unknown }).message));
      } else {
        setError("Gönderilemedi. Bağlantını kontrol edip tekrar dene.");
      }
    }
  };

  return (
    <main className="min-h-screen bg-[#F3F8FA] text-[#0B3A4A]">
      <div className="mx-auto max-w-5xl px-5 py-10 sm:py-16">
        <Link href="/" className="text-sm text-[#45636F] hover:text-[#0B3A4A]">
          ← SinopCepte
        </Link>

        <div className="mt-8 grid gap-10 lg:grid-cols-[1fr_minmax(0,420px)] lg:gap-14">
          <section>
            <h1 className="font-display text-3xl font-bold leading-tight sm:text-4xl">
              Sinop&apos;ta seni arayan, seni bulsun.
            </h1>
            <p className="mt-4 max-w-prose text-[15px] leading-relaxed text-[#45636F]">
              Akşam nereye gideceğine, nöbetçi eczaneye, taksiye SinopCepte&apos;den bakıyorlar. Yolu tarif ederken de
              Google Haritalar&apos;a. İkisinde de doğru konum, saat ve telefonla görünmen için kurulumu biz yapıyoruz.
            </p>

            <ul className="mt-8 divide-y divide-[#D6E4EA] border-y border-[#D6E4EA]">
              {SERVICES.map((s) => (
                <li key={s.value} className="py-4">
                  <h2 className="font-display text-base font-bold">{s.title}</h2>
                  <p className="mt-1 text-sm leading-relaxed text-[#45636F]">{s.body}</p>
                </li>
              ))}
            </ul>

            <p className="mt-6 max-w-prose text-xs leading-relaxed text-[#5E7E8B]">
              Haritada sade bir pin olarak görünmek ücretsiz; her işletmenin konumunu biz giriyoruz. Google ile resmi bir
              ortaklığımız yok, kurulumu işletme adına yapıyoruz. Sahte yorum ya da sıralama vaadi yok.
            </p>
          </section>

          <section className="rounded-2xl border border-[#D6E4EA] bg-[#FFFFFF] p-5 sm:p-6">
            {state === "sent" ? (
              <div className="py-8 text-center" role="status">
                <h2 className="font-display text-xl font-bold">Başvurun alındı</h2>
                <p className="mt-2 text-sm text-[#45636F]">Verdiğin numaradan seni arayacağız.</p>
                <Link href="/" className="mt-5 inline-block text-sm font-semibold hover:underline">
                  Ana sayfaya dön
                </Link>
              </div>
            ) : (
              <form onSubmit={send} className="space-y-4">
                <h2 className="font-display text-lg font-bold">Seni arayalım</h2>

                <label className="block space-y-1.5">
                  <span className="text-xs font-semibold text-[#45636F]">İşletmenin adı</span>
                  <input className={input} value={venueName} onChange={(e) => setVenueName(e.target.value)} maxLength={120} required />
                </label>
                <label className="block space-y-1.5">
                  <span className="text-xs font-semibold text-[#45636F]">Adın</span>
                  <input className={input} value={contactName} onChange={(e) => setContactName(e.target.value)} maxLength={80} autoComplete="name" required />
                </label>
                <label className="block space-y-1.5">
                  <span className="text-xs font-semibold text-[#45636F]">Telefon</span>
                  <input
                    className={input}
                    value={phone}
                    onChange={(e) => setPhone(e.target.value)}
                    type="tel"
                    inputMode="tel"
                    autoComplete="tel"
                    placeholder="05xx xxx xx xx"
                    maxLength={20}
                    required
                  />
                </label>

                <fieldset className="space-y-1.5">
                  <legend className="text-xs font-semibold text-[#45636F]">Ne istiyorsun?</legend>
                  <div className="grid gap-1.5">
                    {[...SERVICES.map((s) => ({ value: s.value, title: s.title })), { value: "diger" as const, title: "Henüz bilmiyorum, konuşalım" }].map((s) => (
                      <label
                        key={s.value}
                        className={`flex cursor-pointer items-center gap-2.5 rounded-xl border px-3 py-2 text-sm transition ${
                          service === s.value ? "border-[#0B3A4A] bg-[#E8F0F3]" : "border-[#D6E4EA] hover:border-[#0B3A4A]/40"
                        }`}
                      >
                        <input
                          type="radio"
                          name="service"
                          value={s.value}
                          checked={service === s.value}
                          onChange={() => setService(s.value)}
                          className="accent-[#0B3A4A]"
                        />
                        {s.title}
                      </label>
                    ))}
                  </div>
                </fieldset>

                <label className="block space-y-1.5">
                  <span className="text-xs font-semibold text-[#45636F]">Not (isteğe bağlı)</span>
                  <textarea
                    className={`${input} min-h-[72px] resize-y`}
                    value={note}
                    onChange={(e) => setNote(e.target.value)}
                    maxLength={500}
                    placeholder="Adres, aranmak istediğin saat..."
                  />
                </label>

                {error && (
                  <p className="text-sm text-[#B3261E]" role="alert">
                    {error}
                  </p>
                )}

                <button
                  type="submit"
                  disabled={state === "sending"}
                  className="w-full rounded-xl bg-[#0B3A4A] px-4 py-3 text-sm font-bold text-[#fff] transition hover:bg-[#0E4A5E] disabled:opacity-60"
                >
                  {state === "sending" ? "Gönderiliyor..." : "Başvuruyu gönder"}
                </button>
                <p className="text-[11px] leading-relaxed text-[#5E7E8B]">
                  Bilgilerin yalnızca seninle iletişim için kullanılır.{" "}
                  <Link href="/kvkk" className="underline">
                    KVKK aydınlatma metni
                  </Link>
                </p>
              </form>
            )}
          </section>
        </div>
      </div>
    </main>
  );
}
