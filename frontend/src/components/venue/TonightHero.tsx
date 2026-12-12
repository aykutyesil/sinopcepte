"use client";

import Link from "next/link";
import type { LiveEvent } from "@/lib/types";
import type { WeatherNow } from "@/lib/weather";
import { sortEventsNewestFirst } from "@/lib/feed";
import { venueHref } from "@/lib/venue-profile";

/** Sinop yarımadasının sadeleştirilmiş kıyı çizgisi: batıdan gelen kıyı, dar kıstak, Boztepe burnu. */
function Coastline() {
  return (
    <svg
      viewBox="0 0 800 120"
      preserveAspectRatio="none"
      aria-hidden="true"
      className="absolute inset-x-0 bottom-0 h-16 sm:h-28 w-full text-[#2F494D]"
    >
      <path
        d="M0 98 C60 96 110 90 170 92 C230 94 270 88 320 84 C360 81 382 78 398 70
           C410 64 418 62 430 63 C446 64 452 58 470 50 C500 37 540 30 590 30
           C640 30 690 38 730 52 C760 62 780 70 800 72 L800 120 L0 120 Z"
        fill="currentColor"
        opacity="0.45"
      />
      <path
        d="M0 98 C60 96 110 90 170 92 C230 94 270 88 320 84 C360 81 382 78 398 70
           C410 64 418 62 430 63 C446 64 452 58 470 50 C500 37 540 30 590 30
           C640 30 690 38 730 52 C760 62 780 70 800 72"
        fill="none"
        stroke="#C9BFAE"
        strokeWidth="1.25"
        strokeOpacity="0.55"
        vectorEffect="non-scaling-stroke"
      />
      {/* Fener: Boztepe burnunun ucu */}
      <circle cx="736" cy="54" r="3" fill="#F2B33D" />
      <circle cx="736" cy="54" r="9" fill="#F2B33D" opacity="0.18" />
    </svg>
  );
}

function greeting(now: Date): string {
  const h = now.getHours();
  if (h < 6) return "Bu gece Sinop'ta";
  if (h < 12) return "Bugün Sinop'ta";
  if (h < 17) return "Bu öğleden sonra Sinop'ta";
  return "Bu akşam Sinop'ta";
}

export function TonightHero({ events, weather }: { events: readonly LiveEvent[]; weather: WeatherNow | null }) {
  const list = sortEventsNewestFirst(events).slice(0, 8);
  const title = greeting(new Date());

  return (
    <section className="relative overflow-hidden rounded-2xl bg-[#15313A] border border-slate-800 mb-4">
      <div className="relative px-4 sm:px-6 pt-5 sm:pt-6 pb-16 sm:pb-28">
        <Coastline />
        <div className="relative flex items-end justify-between gap-4">
          <h2 className="font-display font-extrabold text-[#EEF3F1] text-3xl sm:text-4xl xl:text-5xl tracking-tight leading-none">
            {title}
          </h2>
          {weather && (
            <p className="shrink-0 text-right text-[#C9BFAE] text-sm leading-tight">
              <span className="block font-display text-2xl sm:text-3xl font-bold text-[#EEF3F1]">
                {Math.round(weather.temp)}°
              </span>
              {weather.condition}
            </p>
          )}
        </div>
        <p className="relative mt-2 text-sm text-[#C9BFAE] max-w-prose">
          {list.length > 0
            ? `${list.length} etkinlik var. Nereye gideceğine buradan bak.`
            : "Bugün için eklenmiş etkinlik yok. Mekanlara göz at."}
        </p>
      </div>

      {list.length > 0 && (
        <ul className="relative mb-4 px-4 sm:px-6 flex gap-2.5 overflow-x-auto no-scrollbar snap-x">
          {list.map((ev) => (
            <li key={ev.id} className="snap-start shrink-0 w-60 sm:w-64">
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
