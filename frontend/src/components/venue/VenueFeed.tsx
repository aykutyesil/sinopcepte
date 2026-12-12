"use client";

import { useState, useSyncExternalStore } from "react";
import { useRouter } from "next/navigation";
import { avatarEmoji } from "@/lib/avatars";
import type { AuthUser, Item } from "@/lib/types";
import Link from "next/link";
import { venueCoverPhoto, venueHref } from "@/lib/venue-profile";
import { CheckInModal } from "@/components/CheckInModal";
import { useFeatures } from "@/hooks/useFeatures";
import { SelectVenueModal } from "./SelectVenueModal";

type VenueSubFilter = "all" | "pub" | "kafe" | "tekel" | "eczane" | "taksi";

const SUB_FILTERS: { key: VenueSubFilter; label: string }[] = [
  { key: "all", label: "Tümü" },
  { key: "pub", label: "Pub & Bar" },
  { key: "kafe", label: "Kafe & Bistro" },
  { key: "tekel", label: "Gece Tekel" },
  { key: "eczane", label: "Nöbetçi Eczane" },
  { key: "taksi", label: "Taksi" },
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
  const checkinOn = useFeatures().checkin === true;

  const handleQuickCheckinClick = () => {
    if (!me) {
      router.push("/giris");
      return;
    }
    setIsVenueSelectorOpen(true);
  };

  // İlk çizim sunucuyla aynı (havuz görseli); mount sonrası mekan sahibinin yüklediği foto gelir.
  const useStorage = useSyncExternalStore(noopSubscribe, () => true, () => false);

  const cleanQ = query.toLowerCase().trim();

  const filteredItems = items.filter((item) => {
    if (subFilter === "pub") {
      if (item.category !== "mekan") return false;
      const text = `${item.title} ${item.desc} ${item.badge || ""}`.toLowerCase();
      const isPub = text.includes("pub") || text.includes("bar") || text.includes("bira") || text.includes("kokteyl");
      if (!isPub) return false;
    } else if (subFilter === "kafe") {
      if (item.category !== "mekan") return false;
      const text = `${item.title} ${item.desc} ${item.badge || ""}`.toLowerCase();
      const isPub = text.includes("pub") || text.includes("bar") || text.includes("bira") || text.includes("kokteyl");
      if (isPub) return false;
    } else if (subFilter !== "all" && item.category !== subFilter) {
      return false;
    }

    if (!cleanQ) return true;
    return (
      item.title.toLowerCase().includes(cleanQ) ||
      item.location.toLowerCase().includes(cleanQ) ||
      item.desc.toLowerCase().includes(cleanQ) ||
      item.category.toLowerCase().includes(cleanQ)
    );
  });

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
      {filteredItems.length > 0 ? (
        <div className="grid grid-cols-2 sm:grid-cols-[repeat(auto-fill,minmax(180px,1fr))] gap-2 sm:gap-3" data-testid="venue-grid">
          {filteredItems.map((item) => (
            <Link
              key={item.id}
              href={venueHref(item.id, items)}
              className="group rounded-2xl overflow-hidden border border-[#D6E4EA] bg-[#FFFFFF] hover:border-[#0B3A4A]/40 hover:shadow-md transition min-w-0 flex flex-col"
              title={`${item.title} profili`}
            >
              <span className="block aspect-[4/3] overflow-hidden bg-[#E8F0F3]">
                {/* eslint-disable-next-line @next/next/no-img-element */}
                <img
                  src={venueCoverPhoto(item, useStorage)}
                  alt=""
                  loading="lazy"
                  className="w-full h-full object-cover transition duration-300 group-hover:scale-105"
                />
              </span>
              <span className="block p-3 min-w-0">
                <span className="block font-display text-base font-bold text-[#0B3A4A] leading-tight truncate">{item.title}</span>
                <span className="block text-xs text-[#45636F] truncate mt-1">{item.location}</span>
              </span>
            </Link>
          ))}
        </div>
      ) : (
        <div className="p-8 rounded-2xl bg-[#FFFFFF] border border-slate-800/80 text-center space-y-2">
          <p className="text-sm font-semibold text-white">Aradığınız kriterde mekan bulunamadı</p>
          <p className="text-xs text-slate-400">Filtreleri değiştirmeyi veya aramayı temizlemeyi deneyin.</p>
        </div>
      )}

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
