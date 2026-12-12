"use client";

import Link from "next/link";
import type { LiveEvent } from "@/lib/types";
import { sortEventsNewestFirst } from "@/lib/feed";
import { venueHref } from "@/lib/venue-profile";

function greeting(now: Date): string {
  const h = now.getHours();
  if (h < 6) return "Bu gece Sinop'ta";
  if (h < 12) return "Bugün Sinop'ta";
  if (h < 17) return "Bu öğleden sonra Sinop'ta";
  return "Bu akşam Sinop'ta";
}

export function TonightHero({ events }: { events: readonly LiveEvent[] }) {
  const list = sortEventsNewestFirst(events).slice(0, 6);
  const title = greeting(new Date());

  return (
    <section className="relative overflow-hidden rounded-2xl bg-[#15313A] border border-slate-800 mb-4">
      <div className="px-4 sm:px-6 pt-5 pb-4">
        <div className="relative flex items-end justify-between gap-4">
          <h2 className="font-display font-extrabold text-[#EEF3F1] text-2xl sm:text-3xl xl:text-4xl tracking-tight leading-none">
            {title}
          </h2>
        </div>
        <p className="relative mt-2 text-sm text-[#C9BFAE] max-w-prose">
          {list.length > 0
            ? `${list.length} etkinlik var. Nereye gideceğine buradan bak.`
            : "Bugün için eklenmiş etkinlik yok. Mekanlara göz at."}
        </p>
      </div>

      {list.length > 0 && (
        <ul className="px-4 sm:px-6 pb-4 grid grid-flow-col auto-cols-[minmax(220px,1fr)] gap-2.5 overflow-x-auto no-scrollbar snap-x">
          {list.map((ev) => (
            <li key={ev.id} className="snap-start min-w-0">
              <Link
                href={venueHref(ev.venue)}
                className="block h-full rounded-xl bg-[#0D2025]/90 backdrop-blur border border-slate-800 hover:border-amber-400/60 p-3 transition"
              >
                <span className="block text-xs font-semibold text-amber-300 truncate">{ev.date}</span>
                <span className="mt-1 block font-display font-bold text-[#EEF3F1] leading-snug line-clamp-2">{ev.title}</span>
                <span className="mt-1 block text-xs text-[#C9BFAE] truncate">{ev.venue}</span>
              </Link>
            </li>
          ))}
        </ul>
      )}
    </section>
  );
}
