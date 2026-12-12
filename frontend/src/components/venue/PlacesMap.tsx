"use client";

import { useEffect, useRef } from "react";
import type { Map as LeafletMap, LayerGroup } from "leaflet";
import "leaflet/dist/leaflet.css";
import type { Item } from "@/lib/types";
import { categoryColor, categoryLabel, hasLocation } from "@/lib/places";
import { venueHref } from "@/lib/venue-profile";

const SINOP_CENTER: [number, number] = [42.0255, 35.1515];

function escapeHtml(s: string): string {
  return s.replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c]!);
}

/** Konumu bilinen yerleri kategori renginde pinlerle gösterir (OpenStreetMap). */
export function PlacesMap({ items, allItems }: { items: readonly Item[]; allItems: readonly Item[] }) {
  const boxRef = useRef<HTMLDivElement>(null);
  const mapRef = useRef<LeafletMap | null>(null);
  const layerRef = useRef<LayerGroup | null>(null);
  const located = items.filter(hasLocation);

  // Haritayı bir kez kur (Leaflet yalnız tarayıcıda çalışır).
  useEffect(() => {
    let cancelled = false;
    import("leaflet").then((L) => {
      if (cancelled || !boxRef.current || mapRef.current) return;
      const map = L.map(boxRef.current, { scrollWheelZoom: false }).setView(SINOP_CENTER, 13);
      L.tileLayer("https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png", {
        maxZoom: 19,
        attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> katkıcıları',
      }).addTo(map);
      layerRef.current = L.layerGroup().addTo(map);
      mapRef.current = map;
      window.dispatchEvent(new Event("sinop:map-ready"));
    });
    return () => {
      cancelled = true;
      mapRef.current?.remove();
      mapRef.current = null;
      layerRef.current = null;
    };
  }, []);

  // Süzülen yerler değişince pinleri yeniden çiz.
  const key = located.map((i) => i.id).join(",");
  useEffect(() => {
    const draw = () =>
      import("leaflet").then((L) => {
        const map = mapRef.current;
        const layer = layerRef.current;
        if (!map || !layer) return;
        layer.clearLayers();
        const pts: [number, number][] = [];
        for (const it of located) {
          const color = categoryColor(it.category);
          const marker = L.circleMarker([it.lat, it.lng], {
            radius: 8,
            color: "#fff",
            weight: 2,
            fillColor: color,
            fillOpacity: 1,
          });
          marker.bindPopup(
            `<strong>${escapeHtml(it.title)}</strong><br><span style="color:${color}">${escapeHtml(categoryLabel(it.category))}</span>` +
              `<br><a href="${venueHref(it.id, allItems)}">Ayrıntılar</a>`,
          );
          marker.addTo(layer);
          pts.push([it.lat, it.lng]);
        }
        if (pts.length > 1) map.fitBounds(pts, { padding: [30, 30], maxZoom: 15 });
        else if (pts.length === 1) map.setView(pts[0], 15);
      });
    draw();
    window.addEventListener("sinop:map-ready", draw);
    return () => window.removeEventListener("sinop:map-ready", draw);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [key]);

  return (
    <section className="space-y-2">
      <div className="flex items-baseline justify-between gap-2">
        <h2 className="font-display font-bold text-lg text-[#0B3A4A]">Haritada</h2>
        <span className="text-xs text-[#45636F]">{located.length} yer işaretli</span>
      </div>
      <div ref={boxRef} className="h-[420px] sm:h-[520px] w-full rounded-2xl overflow-hidden border border-[#D6E4EA] z-0" />
    </section>
  );
}
