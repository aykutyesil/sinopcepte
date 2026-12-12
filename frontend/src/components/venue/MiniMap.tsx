import { LAND_PATH, project } from "@/lib/sinop-map";
import { MAJOR_ROADS, MID_ROADS, MINOR_ROADS, PARK_AREAS } from "@/lib/sinop-roads";

/**
 * Harita katmanlarını sayfada bir kez tanımlar; mini haritalar <use> ile bunları yeniden kullanır,
 * böylece her kart için kıyı ve yol verisi tekrar DOM'a yazılmaz.
 */
export function MapSymbols() {
  return (
    <svg width="0" height="0" className="absolute" aria-hidden="true">
      <defs>
        <g id="sinop-mini-layers">
          <path d={LAND_PATH} fill="#F6EEDB" stroke="#0B3A4A" strokeWidth="0.8" />
          <path d={PARK_AREAS} fill="#CFE6C4" />
          <g fill="none" strokeLinecap="round" strokeLinejoin="round">
            <path d={MINOR_ROADS} stroke="#E4D6B6" strokeWidth="0.6" />
            <path d={MID_ROADS} stroke="#FFFFFF" strokeWidth="1.6" />
            <path d={MAJOR_ROADS} stroke="#D9B97A" strokeWidth="2.4" />
            <path d={MAJOR_ROADS} stroke="#FFF6DE" strokeWidth="1.4" />
          </g>
        </g>
      </defs>
    </svg>
  );
}

/** Bir yerin çevresini gösteren küçük çizim harita (kart görseli). */
export function MiniMap({ lat, lng, color }: { lat: number; lng: number; color: string }) {
  const [x, y] = project(lat, lng);
  const w = 64;
  const h = 48;
  return (
    <svg viewBox={`${x - w / 2} ${y - h / 2 - 4} ${w} ${h}`} className="block h-full w-full" aria-hidden="true">
      <rect x={x - 200} y={y - 200} width="400" height="400" fill="#BFE3EE" />
      <use href="#sinop-mini-layers" />
      <circle cx={x} cy={y} r="7" fill={color} opacity="0.18" className="sinop-ping" />
      <g transform={`translate(${x} ${y}) scale(0.45)`}>
        <path d="M0 0 C-7 -9 -9 -13 -9 -17 A9 9 0 1 1 9 -17 C9 -13 7 -9 0 0 Z" fill={color} stroke="#fff" strokeWidth="2" />
        <circle cx="0" cy="-17" r="3.2" fill="#fff" />
      </g>
    </svg>
  );
}
