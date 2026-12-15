"use client";

import { useState } from "react";
import type { LiveEvent, Pharmacy } from "@/lib/types";
import type { WeatherNow } from "@/lib/weather";
import { sortEventsNewestFirst } from "@/lib/feed";
import { Icon } from "../icons";
import { EventDetailModal } from "./EventDetailModal";

// "Şu an Sinop'ta": hava, nöbetçi eczane ve etkinlikler tek kutuda.
// Masaüstünde sağ sütunun tamamı, telefonda başlığın altında tek satırlık özet.

function Row({ icon, label, children }: { icon: "sun" | "pill" | "calendar"; label: string; children: React.ReactNode }) {
  return (
    <div className="flex gap-3 py-3">
      <Icon name={icon} className="mt-0.5 h-5 w-5 shrink-0 text-[#45636F]" />
      <div className="min-w-0 flex-1">
        <p className="text-xs text-[#45636F]">{label}</p>
        {children}
      </div>
    </div>
  );
}

export function CityNowCard({
  weather,
  pharmacy,
  events,
}: {
  weather: WeatherNow | null;
  pharmacy: Pharmacy | null;
  events: readonly LiveEvent[];
}) {
  const [open, setOpen] = useState<LiveEvent | null>(null);
  const list = sortEventsNewestFirst(events).slice(0, 5);
  return (
    <section className="rounded-2xl border border-[#D6E4EA] bg-[#FFFFFF] px-4 py-1" aria-labelledby="city-now-title">
      <h2 id="city-now-title" className="pt-3 font-display text-base font-bold text-[#0B3A4A]">
        Şu an Sinop&apos;ta
      </h2>
      <div className="divide-y divide-[#E8F0F3]">
        {weather && (
          <Row icon="sun" label="Hava">
            <p className="text-sm font-semibold text-[#0B3A4A]">
              {weather.temp}°C, {weather.condition.toLocaleLowerCase("tr")}
            </p>
            <p className="text-xs text-[#45636F]">
              Rüzgâr {weather.windSpeed} km/s · Nem %{weather.humidity}
            </p>
          </Row>
        )}
        {pharmacy && (
          <Row icon="pill" label="Nöbetçi eczane">
            <p className="text-sm font-semibold text-[#0B3A4A]">{pharmacy.name}</p>
            <div className="mt-1 flex gap-3 text-xs font-semibold">
              {pharmacy.phoneFormatted && (
                <a href={`tel:${pharmacy.phoneFormatted.replace(/\s/g, "")}`} className="text-[#0B3A4A] hover:underline">
                  Ara
                </a>
              )}
              {pharmacy.mapUrl && (
                <a href={pharmacy.mapUrl} target="_blank" rel="noopener noreferrer" className="text-[#0B3A4A] hover:underline">
                  Yol tarifi
                </a>
              )}
            </div>
          </Row>
        )}
        {list.length > 0 && (
          <Row icon="calendar" label="Yaklaşan etkinlikler">
            <ul className="-mx-2 mt-1" data-testid="live-events">
              {list.map((ev) => (
                <li key={ev.id}>
                  <button
                    type="button"
                    onClick={() => setOpen(ev)}
                    className="w-full rounded-lg px-2 py-1.5 text-left transition hover:bg-[#E8F0F3]"
                  >
                    <span className="block text-sm font-semibold leading-snug text-[#0B3A4A]">{ev.title}</span>
                    <span className="block text-xs text-[#45636F]">
                      {ev.date} · {ev.venue}
                    </span>
                  </button>
                </li>
              ))}
            </ul>
          </Row>
        )}
      </div>
      {open && <EventDetailModal ev={open} onClose={() => setOpen(null)} />}
    </section>
  );
}

/** Telefon: başlığın altında tek satır. Etkinliğe basınca detayı açılır. */
export function CityNowStrip({
  weather,
  pharmacy,
  events,
}: {
  weather: WeatherNow | null;
  pharmacy: Pharmacy | null;
  events: readonly LiveEvent[];
}) {
  const [open, setOpen] = useState<LiveEvent | null>(null);
  const next = sortEventsNewestFirst(events)[0];
  if (!weather && !pharmacy && !next) return null;
  return (
    <div className="lg:hidden mt-2 flex gap-2 overflow-x-auto no-scrollbar text-xs">
      {weather && (
        <span className="inline-flex shrink-0 items-center gap-1.5 rounded-full border border-[#D6E4EA] bg-[#FFFFFF] px-3 py-1.5 text-[#0B3A4A]">
          <Icon name="sun" className="h-4 w-4 text-[#45636F]" />
          {weather.temp}°C
        </span>
      )}
      {pharmacy && (
        <a
          href={pharmacy.mapUrl || `tel:${pharmacy.phoneFormatted}`}
          className="inline-flex shrink-0 items-center gap-1.5 rounded-full border border-[#D6E4EA] bg-[#FFFFFF] px-3 py-1.5 text-[#0B3A4A]"
        >
          <Icon name="pill" className="h-4 w-4 text-[#45636F]" />
          Nöbetçi: {pharmacy.name}
        </a>
      )}
      {next && (
        <button
          type="button"
          onClick={() => setOpen(next)}
          className="inline-flex shrink-0 items-center gap-1.5 rounded-full border border-[#D6E4EA] bg-[#FFFFFF] px-3 py-1.5 text-[#0B3A4A]"
        >
          <Icon name="calendar" className="h-4 w-4 text-[#45636F]" />
          {next.title}
        </button>
      )}
      {open && <EventDetailModal ev={open} onClose={() => setOpen(null)} />}
    </div>
  );
}
