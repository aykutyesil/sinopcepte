"use client";

import Link from "next/link";
import { useEffect, useMemo, useRef, useState } from "react";
import type { Item } from "@/lib/types";
import { categoryColor, categoryLabel, hasLocation } from "@/lib/places";
import { venueHref } from "@/lib/venue-profile";
import { useFeatures } from "@/hooks/useFeatures";
import { DEFAULT_VIEW, LAND_PATH, project } from "@/lib/sinop-map";
import { MAJOR_ROADS, MID_ROADS, MINOR_ROADS, PARK_AREAS, WATER_AREAS, STREET_LABELS } from "@/lib/sinop-roads";

type View = [number, number, number, number];

const LABELS: { text: string; lat: number; lng: number; sea?: boolean; size?: number }[] = [
  { text: "Karadeniz", lat: 42.062, lng: 35.13, sea: true, size: 22 },
  { text: "Akliman", lat: 42.043, lng: 35.06, sea: true },
  { text: "Boztepe", lat: 42.03, lng: 35.195 },
  { text: "Sinop", lat: 42.021, lng: 35.135, size: 18 },
  { text: "Liman", lat: 42.0175, lng: 35.158, sea: true },
];

/** Pinleri kapsayan görünüm; çok yakın pinlerde bile en az 70 birim genişlik bırakır. */
function fitView(all: [number, number][]): View {
  // Şehirden çok uzak tek tük yerler görünümü küçültmesin: varsayılan çerçevenin çevresindekileri al.
  const [dx, dy, dw, dh] = DEFAULT_VIEW;
  const near = all.filter(([x, y]) => x > dx - 60 && x < dx + dw + 60 && y > dy - 60 && y < dy + dh + 60);
  const points = near.length > 0 ? near : all;
  if (points.length === 0) return DEFAULT_VIEW;
  const xs = points.map((p) => p[0]);
  const ys = points.map((p) => p[1]);
  const pad = 40;
  let x0 = Math.min(...xs) - pad;
  const x1 = Math.max(...xs) + pad;
  let y0 = Math.min(...ys) - pad;
  const y1 = Math.max(...ys) + pad;
  const ratio = DEFAULT_VIEW[2] / DEFAULT_VIEW[3];
  let w = Math.max(x1 - x0, 70);
  const h = Math.max(y1 - y0, w / ratio);
  w = Math.max(w, h * ratio);
  const cx = (x0 + x1) / 2;
  const cy = (y0 + y1) / 2;
  x0 = cx - w / 2;
  y0 = cy - h / 2;
  return [x0, y0, w, h];
}

function useAnimatedView(target: View, instant: boolean): View {
  const [view, setView] = useState<View>(target);
  const from = useRef<View>(target);
  useEffect(() => {
    const reduce = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    const start = performance.now();
    const a = from.current;
    const dur = reduce || instant ? 0 : 700;
    let raf = 0;
    const step = (t: number) => {
      const k = dur === 0 ? 1 : Math.min(1, (t - start) / dur);
      const e = 1 - Math.pow(1 - k, 3);
      const v = a.map((n, i) => n + (target[i] - n) * e) as View;
      from.current = v;
      setView(v);
      if (k < 1) raf = requestAnimationFrame(step);
    };
    raf = requestAnimationFrame(step);
    return () => cancelAnimationFrame(raf);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [target.join(","), instant]);
  return view;
}

/** Sinop'un çizim haritası: gerçek kıyı çizgisi, kategori renginde pinler. */
export function SinopMap({
  items,
  allItems,
  focus = null,
}: {
  items: readonly Item[];
  allItems: readonly Item[];
  /** Karttaki "Haritada" düğmesi: bu yere yakınlaş ve seç. `n` her basışta değişir. */
  focus?: { id: string; n: number } | null;
}) {
  const businessOn = useFeatures().business === true;
  const located = useMemo(
    () => items.filter(hasLocation).map((it) => ({ it, p: project(it.lat, it.lng) })),
    [items],
  );
  const key = located.map((l) => l.it.id).join(",");
  // Seçim, süzme değişince kendiliğinden düşer (seçim hangi listeye aitse onunla saklanır).
  const [pick, setPick] = useState<{ key: string; id: string } | null>(null);
  const selected = pick?.key === key ? pick.id : null;
  const setSelected = (id: string | null) => setPick(id ? { key, id } : null);
  const sel = located.find((l) => l.it.id === selected) ?? null;

  // Kümeye basınca o bölgeye yakınlaş; süzme değişince yakınlaşma sıfırlanır.
  const [zoom, setZoom] = useState<{ key: string; view: View; instant?: boolean } | null>(null);
  const fitted = useMemo(() => fitView(located.map((l) => l.p)), [located]);
  const target = zoom?.key === key ? zoom.view : fitted;
  const view = useAnimatedView(target, zoom?.key === key && !!zoom.instant);

  // Yakınlaştır/uzaklaştır/kaydır: tekerlek, sürükleme, iki parmak, +/− düğmeleri.
  const svgRef = useRef<SVGSVGElement>(null);
  const [big, setBig] = useState(false);
  const live = useRef({ target, key });
  useEffect(() => {
    live.current = { target, key };
  });
  const dragged = useRef(false);
  const zoomAt = (factor: number, fx = 0.5, fy = 0.5, instant = false) => {
    const [x, y, w, h] = live.current.target;
    const nw = Math.min(1400, Math.max(60, w * factor));
    const k = nw / w;
    const nh = h * k;
    const next: View = [x + (w - nw) * fx, y + (h - nh) * fy, nw, nh];
    setZoom({ key: live.current.key, view: next, instant });
    live.current.target = next;
  };
  useEffect(() => {
    const el = svgRef.current;
    if (!el) return;
    const onWheel = (e: WheelEvent) => {
      e.preventDefault();
      const r = el.getBoundingClientRect();
      const [fx, fy] = toFrac(r, e.clientX, e.clientY);
      zoomAt(Math.exp(e.deltaY * 0.0015), fx, fy, true);
    };
    // Ekran noktasını görünümün içinde 0–1 orana çevir (çizim kutuya ortalanır).
    const toFrac = (r: DOMRect, cx: number, cy: number): [number, number] => {
      const [, , w, h] = live.current.target;
      const k = Math.max(w / r.width, h / r.height);
      return [0.5 + ((cx - r.left - r.width / 2) * k) / w, 0.5 + ((cy - r.top - r.height / 2) * k) / h];
    };
    const pts = new Map<number, { x: number; y: number }>();
    let last: { cx: number; cy: number; d: number } | null = null;
    const summary = () => {
      const a = [...pts.values()];
      const cx = a.reduce((s, p) => s + p.x, 0) / a.length;
      const cy = a.reduce((s, p) => s + p.y, 0) / a.length;
      const d = a.length > 1 ? Math.hypot(a[0].x - a[1].x, a[0].y - a[1].y) : 0;
      return { cx, cy, d };
    };
    const onDown = (e: PointerEvent) => {
      pts.set(e.pointerId, { x: e.clientX, y: e.clientY });
      last = summary();
      dragged.current = false;
    };
    const onMove = (e: PointerEvent) => {
      if (!pts.has(e.pointerId) || !last) return;
      pts.set(e.pointerId, { x: e.clientX, y: e.clientY });
      const now = summary();
      const r = el.getBoundingClientRect();
      const [x, y, w, h] = live.current.target;
      const k = Math.max(w / r.width, h / r.height); // SVG birimi / piksel (kenar boşluklu çizimde)
      const dx = (now.cx - last.cx) * k;
      const dy = (now.cy - last.cy) * k;
      if (!dragged.current && Math.hypot(now.cx - last.cx, now.cy - last.cy) < 4 && !(last.d && now.d)) return;
      if (!dragged.current) {
        try {
          el.setPointerCapture(e.pointerId);
        } catch {
          // İşaretçi yakalanamasa da sürükleme sürer.
        }
      }
      dragged.current = true;
      let view: View = [x - dx, y - dy, w, h];
      if (last.d && now.d) {
        const f = Math.min(1400 / w, Math.max(60 / w, last.d / now.d));
        const [fx, fy] = toFrac(r, now.cx, now.cy);
        view = [view[0] + w * (1 - f) * fx, view[1] + h * (1 - f) * fy, w * f, h * f];
      }
      setZoom({ key: live.current.key, view, instant: true });
      live.current.target = view; // sonraki hareket bu konumdan devam etsin
      last = now;
    };
    const onUp = (e: PointerEvent) => {
      pts.delete(e.pointerId);
      last = pts.size ? summary() : null;
    };
    el.addEventListener("wheel", onWheel, { passive: false });
    el.addEventListener("pointerdown", onDown);
    el.addEventListener("pointermove", onMove);
    el.addEventListener("pointerup", onUp);
    el.addEventListener("pointercancel", onUp);
    return () => {
      el.removeEventListener("wheel", onWheel);
      el.removeEventListener("pointerdown", onDown);
      el.removeEventListener("pointermove", onMove);
      el.removeEventListener("pointerup", onUp);
      el.removeEventListener("pointercancel", onUp);
    };
    // zoomAt yalnız ref ve setState kullanır; bir kez bağlamak yeterli.
  }, []);
  const zoomed = zoom?.key === key;

  // Odak isteği geldiğinde (render sırasında, bir kez) yakınlaş ve seç.
  const [handledFocus, setHandledFocus] = useState<number | null>(null);
  if (focus && focus.n !== handledFocus) {
    setHandledFocus(focus.n);
    const hit = located.find((l) => l.it.id === focus.id);
    if (hit) {
      const [px, py] = hit.p;
      setZoom({ key, view: [px - 50, py - 30, 100, 60] });
      setPick({ key, id: hit.it.id });
    }
  }
  // En fazla yakınlaşmada bile ayrılmayan küme: pinleri çember şeklinde yay.
  const [spread, setSpread] = useState<{ key: string; ids: string } | null>(null);

  const spreadKey = spread?.key === key ? spread.ids : "";
  // Ekranda birbirine 26 pikselden yakın pinleri tek sayılı balonda topla.
  const clusters = useMemo(() => {
    const r = 26 * (target[2] / 700);
    const out: { x: number; y: number; members: typeof located }[] = [];
    const spreadIds = spreadKey ? new Set(spreadKey.split(",")) : null;
    for (const l of located) {
      if (spreadIds?.has(l.it.id)) continue;
      const c = out.find((o) => Math.hypot(o.x - l.p[0], o.y - l.p[1]) < r);
      if (c) {
        c.members.push(l);
        c.x = c.members.reduce((a, m) => a + m.p[0], 0) / c.members.length;
        c.y = c.members.reduce((a, m) => a + m.p[1], 0) / c.members.length;
      } else out.push({ x: l.p[0], y: l.p[1], members: [l] });
    }
    return out;
  }, [located, target, spreadKey]);
  const unit = view[2] / 700; // pin ve yazı boyutu yakınlaşmada sabit görünsün

  return (
    <section className="space-y-2">
      <div className="flex items-baseline justify-between gap-2">
        <h2 className="font-display font-bold text-lg text-[#0B3A4A]">Haritada</h2>
        <span className="text-xs text-[#45636F]">
          {located.length} yer işaretli
          {items.length > located.length && ` · ${items.length - located.length} yerin konumu henüz girilmedi`}
          {businessOn && (
            <>
              {" · "}
              <Link href="/isletmeler" className="font-semibold text-[#0B3A4A] underline-offset-2 hover:underline">
                Mekanın burada mı?
              </Link>
            </>
          )}
        </span>
      </div>

      <div className="relative overflow-hidden rounded-2xl border border-[#D6E4EA] bg-[#BFE3EE]">
        <svg
          ref={svgRef}
          viewBox={view.join(" ")}
          className={`block w-full select-none touch-none transition-[height] duration-300 ${big ? "h-[440px] sm:h-[560px]" : "h-[240px] sm:h-[300px]"} cursor-grab active:cursor-grabbing`}
          role="img"
          aria-label="Sinop haritası"
          onClickCapture={(e) => {
            // Sürükleme bittiğinde pin/küme tıklaması sayılmasın.
            if (dragged.current) {
              e.stopPropagation();
              dragged.current = false;
            }
          }}
          onClick={() => setSelected(null)}
        >
          <defs>
            <pattern id="waves" width="60" height="24" patternUnits="userSpaceOnUse">
              <path d="M0 12 q15 -8 30 0 t30 0" fill="none" stroke="#fff" strokeOpacity="0.45" strokeWidth="1.5" />
            </pattern>
          </defs>

          <rect x="-400" y="-400" width="2000" height="1800" fill="#BFE3EE" />
          <g className="sinop-waves">
            <rect x="-400" y="-400" width="2000" height="1800" fill="url(#waves)" />
          </g>

          {/* Kıyı gölgesi + kara */}
          <path d={LAND_PATH} fill="#E2D3AE" transform="translate(3 4)" />
          <path d={LAND_PATH} fill="#F6EEDB" stroke="#0B3A4A" strokeWidth={1.6 * unit} strokeLinejoin="round" />

          {/* Parklar, su, sokaklar (OSM) */}
          <path d={PARK_AREAS} fill="#CFE6C4" />
          <path d={WATER_AREAS} fill="#BFE3EE" />
          <g fill="none" strokeLinecap="round" strokeLinejoin="round">
            <path d={MINOR_ROADS} stroke="#E4D6B6" strokeWidth={1.1 * unit} />
            <path d={MID_ROADS} stroke="#FFFFFF" strokeWidth={3 * unit} />
            <path d={MAJOR_ROADS} stroke="#D9B97A" strokeWidth={4.6 * unit} />
            <path d={MAJOR_ROADS} stroke="#FFF6DE" strokeWidth={2.8 * unit} />
          </g>
          {unit < 0.55 &&
            STREET_LABELS.map((l) => (
              <text key={l.text} x={l.x} y={l.y} textAnchor="middle" fontSize={10 * unit} fill="#8A6A3B"
                stroke="#F6EEDB" strokeWidth={3 * unit} paintOrder="stroke" className="pointer-events-none">
                {l.text}
              </text>
            ))}

          {LABELS.map((l) => {
            const [x, y] = project(l.lat, l.lng);
            return (
              <text
                key={l.text}
                x={x}
                y={y}
                textAnchor="middle"
                fontSize={(l.size ?? 14) * unit}
                fill={l.sea ? "#1F6F8B" : "#8A6A3B"}
                fontStyle={l.sea ? "italic" : "normal"}
                fontWeight={600}
                letterSpacing={l.sea ? 2 * unit : 0}
                className="font-display pointer-events-none"
              >
                {l.text}
              </text>
            );
          })}

          {/* Liman teknesi */}
          {(() => {
            const [bx, by] = project(42.0185, 35.153);
            return (
              <g transform={`translate(${bx} ${by}) scale(${unit})`} className="pointer-events-none">
                <g className="sinop-boat">
                  <path d="M-10 0 h20 l-4 5 h-12 z" fill="#C8352B" />
                  <path d="M0 0 v-12 l7 10 z" fill="#fff" stroke="#0B3A4A" strokeWidth="0.8" />
                </g>
              </g>
            );
          })()}

          {spread?.key === key &&
            (() => {
              const ms = located.filter((l) => spread.ids.split(",").includes(l.it.id));
              const cx = ms.reduce((a, m) => a + m.p[0], 0) / ms.length;
              const cy = ms.reduce((a, m) => a + m.p[1], 0) / ms.length;
              const rad = (ms.length > 6 ? 40 : 28) * unit;
              return ms.map(({ it }, i) => {
                const ang = (i / ms.length) * Math.PI * 2 - Math.PI / 2;
                const x = cx + Math.cos(ang) * rad;
                const y = cy + Math.sin(ang) * rad + 10 * unit;
                const color = categoryColor(it.category);
                const active = it.id === selected;
                return (
                  <g key={it.id}>
                    <line x1={cx} y1={cy} x2={x} y2={y} stroke="#0B3A4A" strokeOpacity="0.35" strokeWidth={1.2 * unit} />
                    <g
                      transform={`translate(${x} ${y}) scale(${unit * (active ? 1.35 : 1)})`}
                      className="cursor-pointer"
                      role="button"
                      aria-label={it.title}
                      onClick={(e) => {
                        e.stopPropagation();
                        setSelected(it.id);
                      }}
                    >
                      <g className="sinop-pin">
                        <path d="M0 0 C-7 -9 -9 -13 -9 -17 A9 9 0 1 1 9 -17 C9 -13 7 -9 0 0 Z" fill={color} stroke="#fff" strokeWidth="1.5" />
                        <circle cx="0" cy="-17" r="3.2" fill="#fff" />
                      </g>
                    </g>
                  </g>
                );
              });
            })()}
          {clusters.map((c, i) => {
            if (c.members.length > 1) {
              const colors = [...new Set(c.members.map((m) => categoryColor(m.it.category)))];
              return (
                <g
                  key={c.members[0].it.id}
                  transform={`translate(${c.x} ${c.y}) scale(${unit})`}
                  className="cursor-pointer"
                  role="button"
                  aria-label={`${c.members.length} yer`}
                  onClick={(e) => {
                    e.stopPropagation();
                    setSelected(null);
                    const next = fitView(c.members.map((m) => m.p));
                    // Daha fazla yakınlaşma ayırmayacaksa (aynı/çok yakın konum) yay.
                    if (next[2] >= target[2] * 0.85 || next[2] <= 71) {
                      setSpread({ key, ids: c.members.map((m) => m.it.id).join(",") });
                    } else {
                      setZoom({ key, view: next });
                    }
                  }}
                >
                  <g className="sinop-pin" style={{ animationDelay: `${Math.min(i, 30) * 25}ms` }}>
                    <circle r="15" fill={colors.length === 1 ? colors[0] : "#0B3A4A"} stroke="#fff" strokeWidth="2.5" />
                    <circle r="19" fill="none" stroke={colors.length === 1 ? colors[0] : "#0B3A4A"} strokeOpacity="0.3" strokeWidth="3" />
                    <text y="4.5" textAnchor="middle" fontSize="13" fontWeight="700" fill="#fff">{c.members.length}</text>
                  </g>
                </g>
              );
            }
            const { it, p } = c.members[0];
            const color = categoryColor(it.category);
            const active = it.id === selected;
            return (
              <g
                key={it.id}
                transform={`translate(${p[0]} ${p[1]}) scale(${unit * (active ? 1.35 : 1)})`}
                className="cursor-pointer"
                onClick={(e) => {
                  e.stopPropagation();
                  setSelected(it.id);
                }}
                role="button"
                aria-label={it.title}
              >
                <g className="sinop-pin" style={{ animationDelay: `${Math.min(i, 30) * 25}ms` }}>
                  <ellipse cx="0" cy="0" rx="5" ry="2" fill="#0B3A4A" opacity="0.25" />
                  <path d="M0 0 C-7 -9 -9 -13 -9 -17 A9 9 0 1 1 9 -17 C9 -13 7 -9 0 0 Z" fill={color} stroke="#fff" strokeWidth="1.5" />
                  <circle cx="0" cy="-17" r="3.2" fill="#fff" />
                </g>
              </g>
            );
          })}
        </svg>

        {sel && (
          <div className="absolute left-3 top-3 z-10 w-60 max-w-[calc(100%-1.5rem)] rounded-xl border border-[#D6E4EA] bg-[#FFFFFF] p-3 shadow-lg">
            <span className="block text-xs font-semibold" style={{ color: categoryColor(sel.it.category) }}>
              {categoryLabel(sel.it.category)}
            </span>
            <span className="mt-0.5 block font-display font-bold text-[#0B3A4A] leading-snug">{sel.it.title}</span>
            <Link href={venueHref(sel.it.id, allItems)} className="mt-2 inline-block text-xs font-semibold text-[#C8352B] hover:underline">
              Ayrıntıları gör
            </Link>
          </div>
        )}

        <button
          type="button"
          onClick={() => setBig((b) => !b)}
          className="absolute bottom-8 left-3 z-10 rounded-full border border-[#D6E4EA] bg-[#FFFFFF] px-3 py-1.5 text-xs font-semibold text-[#0B3A4A] shadow hover:bg-[#E8F0F3]"
        >
          {big ? "Küçült" : "Büyüt"}
        </button>

        <div className="absolute bottom-8 right-3 z-10 flex flex-col overflow-hidden rounded-xl border border-[#D6E4EA] bg-[#FFFFFF] shadow">
          <button type="button" aria-label="Yakınlaştır" onClick={() => zoomAt(0.6)} className="h-9 w-9 text-lg font-bold text-[#0B3A4A] hover:bg-[#E8F0F3]">
            +
          </button>
          <button type="button" aria-label="Uzaklaştır" onClick={() => zoomAt(1 / 0.6)} className="h-9 w-9 border-t border-[#D6E4EA] text-lg font-bold text-[#0B3A4A] hover:bg-[#E8F0F3]">
            −
          </button>
        </div>

        {zoomed && (
          <button
            type="button"
            onClick={() => {
              setZoom(null);
              setSpread(null);
            }}
            className="absolute right-3 top-3 z-10 rounded-full bg-[#0B3A4A] px-3 py-1.5 text-xs font-semibold text-[#fff] shadow"
          >
            Tümünü göster
          </button>
        )}

        <span className="absolute bottom-1.5 right-2 text-[10px] text-[#1F6F8B]/80">Harita verisi © OpenStreetMap katkıcıları</span>
      </div>
    </section>
  );
}
