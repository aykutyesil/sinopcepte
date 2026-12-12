"use client";

import Link from "next/link";
import type { LiveEvent, Pharmacy } from "@/lib/types";
import type { WeatherNow } from "@/lib/weather";
import { sortEventsNewestFirst } from "@/lib/feed";
import { venueHref } from "@/lib/venue-profile";

// Liman fotoğrafı: frontend/public/brand/sinop-hero.jpg. Dosya yoksa deniz mavisi zemin kalır.
const HERO_PHOTO = "/brand/sinop-hero.jpg";

/** Açılış: liman fotoğrafı üstünde "Sinop'ta ne var?", altında bugünün etkinlikleri. */
export function TonightHero({
  events,
  weather,
  pharmacy,
}: {
  events: readonly LiveEvent[];
  weather: WeatherNow | null;
  pharmacy: Pharmacy | null;
}) {
  const list = sortEventsNewestFirst(events).slice(0, 6);
  const facts = [
    weather ? `${Math.round(weather.temp)}° ${weather.condition.toLocaleLowerCase("tr-TR")}` : null,
    pharmacy ? `Nöbetçi: ${pharmacy.name}` : null,
  ].filter(Boolean);

  return (
    <section className="mb-5 overflow-hidden rounded-2xl border border-[#D6E4EA] bg-[#FFFFFF]">
      <div
        className="relative min-h-44 sm:min-h-56 bg-[#0B3A4A] bg-cover bg-center"
        style={{ backgroundImage: `linear-gradient(90deg, rgba(11,58,74,.88) 0%, rgba(11,58,74,.35) 60%, rgba(11,58,74,.05) 100%), url(${HERO_PHOTO})` }}
      >
        <div className="relative px-5 sm:px-8 py-7 sm:py-10 max-w-xl">
          <h2 className="font-display font-extrabold text-[#fff] text-3xl sm:text-5xl tracking-tight leading-[1.05]">
            Sinop&apos;ta ne var?
          </h2>
          {facts.length > 0 && <p className="mt-3 text-sm sm:text-base text-[#E8F0F3]">{facts.join("  ·  ")}</p>}
        </div>
      </div>

      {list.length > 0 && (
        <div className="px-4 sm:px-6 py-4">
          <h3 className="font-display font-bold text-[#0B3A4A] text-base mb-2.5">Bugün ve bu akşam</h3>
          <ul className="grid grid-flow-col auto-cols-[minmax(220px,1fr)] gap-2.5 overflow-x-auto no-scrollbar snap-x">
            {list.map((ev) => (
              <li key={ev.id} className="snap-start min-w-0">
                <Link
                  href={venueHref(ev.venue)}
                  className="block h-full rounded-xl bg-[#F4F8FA] border border-[#D6E4EA] hover:border-[#0B3A4A]/40 p-3 transition"
                >
                  <span className="block text-xs font-semibold text-[#2A8C6E] truncate">{ev.date}</span>
                  <span className="mt-1 block font-display font-bold text-[#0B3A4A] leading-snug line-clamp-2">{ev.title}</span>
                  <span className="mt-1 block text-xs text-[#45636F] truncate">{ev.venue}</span>
                </Link>
              </li>
            ))}
          </ul>
        </div>
      )}
    </section>
  );
}
