"use client";

import { useRef, useState, useSyncExternalStore } from "react";
import { useRouter } from "next/navigation";
import { avatarEmoji } from "@/lib/avatars";
import type { AuthUser, Item } from "@/lib/types";
import Link from "next/link";
import { venueCoverPhoto, venueHasOwnPhoto, venueHref } from "@/lib/venue-profile";
import { CheckInModal } from "@/components/CheckInModal";
import { useFeatures } from "@/hooks/useFeatures";
import { SelectVenueModal } from "./SelectVenueModal";
import { SinopMap } from "./SinopMap";
import { PLACE_CATEGORIES, categoryColor, categoryLabel, categoryShort, hasLocation, type PlaceCategory } from "@/lib/places";
import { MapSymbols, MiniMap } from "./MiniMap";
import { Icon, type IconName } from "../icons";

const CATEGORY_ICONS: Record<string, IconName> = {
  kahvalti: "egg", yemek: "plate", kahve: "cup", mekan: "venue", cocuk: "tree", plaj: "wave",
  gezi: "castle", eczane: "pill", tekel: "cart", taksi: "car", cicek: "flower",
};

type VenueSubFilter = "all" | PlaceCategory;

const SUB_FILTERS: { key: VenueSubFilter; label: string }[] = [
  { key: "all", label: "Tümü" },
  ...PLACE_CATEGORIES.map((c) => ({ key: c.key, label: c.label })),
];

const noopSubscribe = () => () => {};

export function VenueFeed({
  items,
  me,
  query = "",
}: {
  items: readonly Item[];
  me?: AuthUser | null;
  query?: string;
}) {
  const router = useRouter();
  const [subFilter, setSubFilter] = useState<VenueSubFilter>("all");
  const [isVenueSelectorOpen, setIsVenueSelectorOpen] = useState(false);
  const [selectedVenueForCheckin, setSelectedVenueForCheckin] = useState<Item | null>(null);
  const features = useFeatures();
  const checkinOn = features.checkin === true;
  const businessOn = features.business === true;

  const handleQuickCheckinClick = () => {
    if (!me) {
      router.push("/giris");
      return;
    }
    setIsVenueSelectorOpen(true);
  };

  // İlk çizim sunucuyla aynı (havuz görseli); mount sonrası mekan sahibinin yüklediği foto gelir.
  const useStorage = useSyncExternalStore(noopSubscribe, () => true, () => false);

  // "Haritada" düğmesi: haritayı o yere yakınlaştır ve görünür alana kaydır.
  const [mapFocus, setMapFocusState] = useState<{ id: string; n: number } | null>(null);
  const mapRef = useRef<HTMLDivElement>(null);
  const setMapFocus = (f: { id: string; n: number }) => {
    setMapFocusState(f);
    mapRef.current?.scrollIntoView({ behavior: "smooth", block: "start" });
  };

  const cleanQ = query.toLowerCase().trim();

  const filteredItems = items.filter((item) => {
    if (subFilter !== "all" && item.category !== subFilter) return false;

    if (!cleanQ) return true;
    return (
      item.title.toLowerCase().includes(cleanQ) ||
      item.location.toLowerCase().includes(cleanQ) ||
      (item.desc ?? "").toLowerCase().includes(cleanQ) ||
      item.category.toLowerCase().includes(cleanQ)
    );
  });

  // İlk 12 kart; "Daha fazla göster" 12'şer ekler. Filtre/arama değişince başa döner.
  const PAGE = 12;
  const listKey = `${subFilter}|${cleanQ}`;
  const [shown, setShown] = useState<{ key: string; n: number }>({ key: listKey, n: PAGE });
  const visibleCount = shown.key === listKey ? shown.n : PAGE;
  const visibleItems = filteredItems.slice(0, visibleCount);

  return (
    <div className="space-y-4">
      {/* Twitter (X) Tarzı Sade Check-In Kutusu */}
      {checkinOn && (
      <section className="p-3 sm:p-4 rounded-xl bg-[#FFFFFF] border border-slate-800/80 flex items-center gap-3">
        <div className="w-9 h-9 rounded-full bg-slate-800 text-slate-300 border border-slate-700 flex items-center justify-center text-base shrink-0 select-none">
          {me ? avatarEmoji(me.avatar) : "👤"}
        </div>
        <button
          type="button"
          onClick={handleQuickCheckinClick}
          className="flex-1 text-left px-3.5 py-2 rounded-lg bg-[#EAF2F5] hover:bg-slate-900 border border-slate-800/80 text-xs sm:text-sm text-slate-400 hover:text-slate-300 transition flex items-center justify-between"
        >
          <span className="truncate">📍 Şu an hangi mekandasın? Bir check-in bırak...</span>
          <span className="hidden xs:inline-block px-2.5 py-1 rounded-md bg-white text-slate-950 font-bold text-xs shrink-0 ml-2">
            Check-in
          </span>
        </button>
      </section>
      )}

      {/* Alt Kategori Filtre Çipleri */}
      <div className="flex items-center gap-1.5 overflow-x-auto pb-1 scrollbar-none">
        {SUB_FILTERS.map((f) => {
          const isSelected = subFilter === f.key;
          return (
            <button
              key={f.key}
              type="button"
              onClick={() => setSubFilter(f.key)}
              className={`transition shrink-0 ${
                isSelected
                  ? "bg-[#0B3A4A] text-[#F4F8FA] font-semibold text-sm px-3.5 py-1.5 rounded-full"
                  : "text-[#45636F] hover:text-[#0B3A4A] hover:bg-slate-900 text-sm px-3.5 py-1.5 rounded-full border border-slate-800"
              }`}
            >
              {f.label}
            </button>
          );
        })}
      </div>

      {/* Mekan isimleri: sade grid, tıklayınca mekan profili */}
      <div ref={mapRef} className="scroll-mt-24">
        <SinopMap items={filteredItems} allItems={items} focus={mapFocus} />
      </div>

      {filteredItems.length > 0 ? (
        <div className="grid grid-cols-[repeat(auto-fill,minmax(min(100%,280px),1fr))] gap-2.5 sm:gap-3" data-testid="venue-grid">
          {visibleItems.map((item) => {
            const color = categoryColor(item.category);
            const phone = (item.phone ?? "").replace(/\s/g, "");
            const rating = item.rating ? Number(item.rating) : null;
            return (
              <article
                key={item.id}
                className="group relative flex min-w-0 items-center gap-3 rounded-2xl border border-[#D6E4EA] bg-[#FFFFFF] p-2.5 pr-3 transition hover:border-[#0B3A4A]/40"
              >
                <div className="relative h-[72px] w-[72px] shrink-0 overflow-hidden rounded-xl bg-[#E8F0F3]">
                  {venueHasOwnPhoto(item, useStorage) ? (
                    // eslint-disable-next-line @next/next/no-img-element
                    <img src={venueCoverPhoto(item, useStorage)} alt="" loading="lazy" className="h-full w-full object-cover" />
                  ) : hasLocation(item) ? (
                    <MiniMap lat={item.lat} lng={item.lng} color={color} />
                  ) : (
                    <div className="flex h-full w-full items-center justify-center" style={{ backgroundColor: `${color}1F`, color }} aria-hidden="true">
                      <Icon name={CATEGORY_ICONS[item.category] ?? "pin"} className="h-7 w-7" />
                    </div>
                  )}
                </div>

                <div className="min-w-0 flex-1">
                  <Link
                    href={venueHref(item.id, items)}
                    className="block truncate font-display text-[15px] font-bold leading-snug text-[#0B3A4A] after:absolute after:inset-0 after:rounded-2xl after:content-['']"
                  >
                    {item.title}
                  </Link>
                  <p className="mt-0.5 flex min-w-0 items-center gap-1.5 text-xs text-[#45636F]">
                    <span className="inline-block h-2 w-2 shrink-0 rounded-full" style={{ backgroundColor: color }} aria-hidden="true" />
                    <span className="shrink-0">{categoryShort(item.category)}</span>
                    <span className="sr-only">({categoryLabel(item.category)})</span>
                    {item.location && (
                      <>
                        <span aria-hidden="true">·</span>
                        <span className="truncate">{item.location.replace(/^📍\s*/, "")}</span>
                      </>
                    )}
                  </p>
                  {rating !== null && !Number.isNaN(rating) && (
                    <p className="mt-0.5 text-xs font-semibold text-[#0B3A4A]">
                      <span className="text-[#C27B12]" aria-hidden="true">★</span> {rating.toFixed(1)}
                      <span className="sr-only"> puan</span>
                    </p>
                  )}
                </div>

                <div className="relative z-10 flex shrink-0 items-center gap-1">
                  {hasLocation(item) && (
                    <button
                      type="button"
                      onClick={() => setMapFocus({ id: item.id, n: Date.now() })}
                      className="rounded-lg p-2 text-[#45636F] transition hover:bg-[#E8F0F3] hover:text-[#0B3A4A]"
                      aria-label={`${item.title} haritada göster`}
                      title="Haritada göster"
                    >
                      <Icon name="pin" className="h-5 w-5" />
                    </button>
                  )}
                  {phone && (
                    <a
                      href={`tel:${phone}`}
                      className="rounded-lg p-2 text-[#45636F] transition hover:bg-[#E8F0F3] hover:text-[#0B3A4A]"
                      aria-label={`${item.title} ara`}
                      title="Ara"
                    >
                      <Icon name="phone" className="h-5 w-5" />
                    </a>
                  )}
                </div>
              </article>
            );
          })}
        </div>
      ) : null}
      {filteredItems.length > visibleCount && (
        <div className="flex flex-col items-center gap-1 pt-1">
          <button
            type="button"
            onClick={() => setShown({ key: listKey, n: visibleCount + PAGE })}
            className="rounded-full border border-[#0B3A4A]/25 bg-[#FFFFFF] px-5 py-2 text-sm font-semibold text-[#0B3A4A] transition hover:bg-[#E8F0F3]"
          >
            Daha fazla göster
          </button>
          <span className="text-xs text-[#45636F]">
            {visibleCount} / {filteredItems.length} yer
          </span>
        </div>
      )}
      {filteredItems.length === 0 && (
        <div className="p-8 rounded-2xl bg-[#FFFFFF] border border-slate-800/80 text-center space-y-2">
          <p className="text-sm font-semibold text-white">Aradığınız kriterde mekan bulunamadı</p>
          <p className="text-xs text-slate-400">Filtreleri değiştirmeyi veya aramayı temizlemeyi deneyin.</p>
        </div>
      )}

      {businessOn && (
        <p className="pt-2 text-center text-xs text-[#4F6F7C]">
          İşletmen mi var?{" "}
          <Link href="/isletmeler" className="font-semibold text-[#0B3A4A] underline-offset-2 hover:underline">
            SinopCepte&apos;de ve Google Haritalar&apos;da görün
          </Link>
        </p>
      )}

      <MapSymbols />

      {/* Mekan Seçim Modalı */}
      <SelectVenueModal
        isOpen={isVenueSelectorOpen}
        onClose={() => setIsVenueSelectorOpen(false)}
        venues={items}
        currentUser={me}
        onSelectVenue={(venue) => {
          setSelectedVenueForCheckin(venue);
          setIsVenueSelectorOpen(false);
        }}
      />

      {/* Check-In Modalı */}
      {selectedVenueForCheckin && checkinOn && (
        <CheckInModal
          item={selectedVenueForCheckin}
          currentUser={me}
          onClose={() => setSelectedVenueForCheckin(null)}
          onChangeVenue={() => {
            setSelectedVenueForCheckin(null);
            setIsVenueSelectorOpen(true);
          }}
          onUpdate={() => {}}
        />
      )}
    </div>
  );
}
