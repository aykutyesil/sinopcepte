"use client";

import { useEffect, useState } from "react";
import { fetchPosts } from "@/lib/posts";
import { fetchConfessionsFromBackend } from "@/lib/confessions";
import { extractTrends, type Trend } from "@/lib/trends";

/** Akış ve itiraflardan çıkan gündem. Tıklanan konu aramaya yazılır. */
export function TrendsCard({ onPick, active }: { onPick: (term: string) => void; active?: string }) {
  const [trends, setTrends] = useState<Trend[] | null>(null);

  useEffect(() => {
    let alive = true;
    Promise.allSettled([fetchPosts(), fetchConfessionsFromBackend("new")]).then(([p, c]) => {
      if (!alive) return;
      const texts = [
        ...(p.status === "fulfilled" ? p.value.map((x) => x.body) : []),
        ...(c.status === "fulfilled" ? c.value.map((x) => x.body) : []),
      ];
      setTrends(extractTrends(texts, 6));
    });
    return () => {
      alive = false;
    };
  }, []);

  return (
    <section className="rounded-2xl border border-[#D6E4EA] bg-[#FFFFFF]" aria-labelledby="gundem-baslik">
      <h2 id="gundem-baslik" className="px-5 pt-4 pb-2 font-display text-lg font-bold text-[#0B3A4A]">
        Sinop gündemi
      </h2>
      {trends === null ? (
        <div className="space-y-2 px-5 pb-5" role="status" aria-label="Gündem yükleniyor">
          {[0, 1, 2].map((i) => (
            <div key={i} className="h-10 animate-pulse rounded-lg bg-[#E3ECF0]" />
          ))}
        </div>
      ) : trends.length === 0 ? (
        <p className="px-5 pb-5 text-sm text-[#45636F]">Henüz gündem oluşmadı. Paylaşımlarda #etiket kullan, burada görünsün.</p>
      ) : (
        <ol className="pb-2">
          {trends.map((t, i) => (
            <li key={t.term}>
              <button
                type="button"
                onClick={() => onPick(active === t.term ? "" : t.term)}
                aria-pressed={active === t.term}
                className={`block w-full px-5 py-2.5 text-left transition hover:bg-[#F4F8FA] ${active === t.term ? "bg-[#E8F0F3]" : ""}`}
              >
                <span className="block text-xs text-[#45636F]">{i + 1}. sırada</span>
                <span className="block font-semibold text-[#0B3A4A]">{t.term}</span>
                <span className="block text-xs text-[#45636F]">{t.count} paylaşım</span>
              </button>
            </li>
          ))}
        </ol>
      )}
    </section>
  );
}
