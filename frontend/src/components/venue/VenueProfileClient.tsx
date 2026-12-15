"use client";

import { useEffect, useMemo, useState } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import type { AuthUser, Item, LiveEvent } from "@/lib/types";
import { fetchMe } from "@/lib/client-api";
import {
  getVenueProfile,
  isVenueOwner,
  getVenueEvents,
  deleteVenueEvent,
  toLiveEvent,
  type VenueProfileData,
  VENUE_UPDATED_EVENT,
} from "@/lib/venue-profile";
import { getCheckInState, formatTimeAtVenue, type VenueCheckInState } from "@/lib/checkin";
import { CheckInModal } from "@/components/CheckInModal";
import { sortEventsNewestFirst } from "@/lib/feed";
import { EditVenueModal } from "./EditVenueModal";
import { CreateVenueEventModal } from "./CreateVenueEventModal";
import { ClaimVenueModal } from "./ClaimVenueModal";
import { Dock } from "../Dock";
import { Icon } from "../icons";
import { NotificationsModal } from "../notifications/NotificationsModal";
import { TAB_PATHS, tabForFilter } from "@/lib/tabs";
import { useFeatures } from "@/hooks/useFeatures";

import { Modal } from "@/components/Modal";
import { avatarEmoji } from "@/lib/avatars";
export function VenueProfileClient({
  item,
  initialProfile,
  allEvents = [],
}: {
  item: Item;
  initialProfile: VenueProfileData;
  allItems?: readonly Item[];
  allEvents?: readonly LiveEvent[];
}) {
  const router = useRouter();
  const [profile, setProfile] = useState<VenueProfileData>(initialProfile);
  const [me, setMe] = useState<AuthUser | null>(null);
  const [meKnown, setMeKnown] = useState(false);
  const [notifOpen, setNotifOpen] = useState(false);
  const [activeTab, setActiveTab] = useState<"menu" | "photos" | "events" | "swarm">(() =>
    initialProfile.menu.length > 0 ? "menu" : initialProfile.photos.length > 0 ? "photos" : "events",
  );
  const features = useFeatures();
  const checkinOn = features.checkin === true;
  const businessOn = features.business === true;

  const [editOpen, setEditOpen] = useState(false);
  const [eventOpen, setEventOpen] = useState(false);
  const [claimOpen, setClaimOpen] = useState(false);
  const [checkInOpen, setCheckInOpen] = useState(false);
  const [selectedPhoto, setSelectedPhoto] = useState<string | null>(null);

  const [checkInState, setCheckInState] = useState<Record<string, VenueCheckInState>>({});

  const refreshProfile = () => {
    setProfile(getVenueProfile(item));
    setCheckInState(getCheckInState());
  };

  useEffect(() => {
    let alive = true;
    const timer = setTimeout(() => {
      if (alive) refreshProfile();
    }, 0);

    fetchMe()
      .then((u) => {
        if (alive) setMe(u);
      })
      .catch(() => {})
      .finally(() => {
        if (alive) setMeKnown(true);
      });

    const onUpdate = () => refreshProfile();
    window.addEventListener(VENUE_UPDATED_EVENT, onUpdate);
    return () => {
      alive = false;
      clearTimeout(timer);
      window.removeEventListener(VENUE_UPDATED_EVENT, onUpdate);
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [item.id]);

  const currentHandle = me?.handle || me?.username;
  const isOwner = isVenueOwner(currentHandle, profile.itemId);

  // Mekana ait etkinlikler (Portal etkinlikleri + mekan sahibinin ekledikleri - en yeni en başta)
  const venueEvents = useMemo(() => {
    const fromPortal = allEvents.filter(
      (e) =>
        e.venue.toLowerCase().includes(profile.title.toLowerCase()) ||
        profile.title.toLowerCase().includes(e.venue.toLowerCase())
    );
    const custom = getVenueEvents(profile.itemId).map(toLiveEvent);
    return sortEventsNewestFirst([...custom, ...fromPortal]);
  }, [allEvents, profile.itemId, profile.title]);

  const venueSwarm = checkInState[profile.itemId];
  const activeUsers = venueSwarm?.activeUsers || [];
  const mayor = venueSwarm?.mayor;

  // Menüyü kategorilerine göre grupla
  const groupedMenu = useMemo(() => {
    const map = new Map<string, typeof profile.menu>();
    profile.menu.forEach((m) => {
      const list = map.get(m.category) || [];
      list.push(m);
      map.set(m.category, list);
    });
    return Array.from(map.entries());
  }, [profile.menu]);

  return (
    <>
    <div className="max-w-[1920px] mx-auto flex min-h-screen w-full lg:px-[5%] bg-[#F4F8FA]">
      <Dock
        filter="mekan"
        onFilter={(f) => router.push(TAB_PATHS[tabForFilter(f)])}
        onSecretTrigger={() => router.push("/")}
        onOpenNotifications={() => setNotifOpen(true)}
        me={meKnown ? me : undefined}
      />
    <div className="flex-1 min-w-0 pb-24 text-[#0B3A4A]">
      <header className="sticky top-0 z-30 border-b border-[#D6E4EA] bg-[#F4F8FA]/95 backdrop-blur px-4 py-3">
        <div className="max-w-4xl mx-auto flex items-center justify-between gap-3">
          <Link
            href="/"
            className="inline-flex items-center gap-1.5 rounded-lg px-2 py-1.5 text-sm font-semibold text-[#0B3A4A] hover:bg-[#E8F0F3]"
          >
            <Icon name="arrowLeft" className="h-4 w-4" />
            Mekanlar
          </Link>
          {isOwner && (
            <button
              type="button"
              onClick={() => setEditOpen(true)}
              className="inline-flex items-center gap-1.5 rounded-lg border border-[#0B3A4A]/30 px-3 py-1.5 text-sm font-semibold text-[#0B3A4A] hover:bg-[#E8F0F3]"
            >
              <Icon name="settings" className="h-4 w-4" />
              Mekanı yönet
            </button>
          )}
        </div>
      </header>

      <main id="icerik" tabIndex={-1} className="max-w-4xl mx-auto px-3 sm:px-6 pt-5 sm:pt-7 space-y-6">
        <section className="rounded-2xl border border-[#D6E4EA] bg-[#FFFFFF] p-5 sm:p-7">
          <div className="flex flex-col sm:flex-row sm:items-start justify-between gap-5">
            <div className="min-w-0 space-y-2">
              <div className="flex items-center gap-2 flex-wrap text-xs">
                {profile.badge && (
                  <span className="rounded-full bg-[#E8F0F3] px-2.5 py-0.5 font-semibold text-[#0B3A4A]">{profile.badge}</span>
                )}
                {profile.rating && (
                  <span className="font-semibold text-[#0B3A4A]">
                    <span className="text-[#C27B12]" aria-hidden="true">★</span> {profile.rating}
                    <span className="sr-only"> puan</span>
                  </span>
                )}
                {profile.ownerHandle && (
                  <Link href={`/u/${profile.ownerHandle}`} className="text-[#45636F] hover:text-[#0B3A4A] hover:underline">
                    İşletmeci: @{profile.ownerHandle}
                  </Link>
                )}
              </div>

              <h1 className="font-display text-2xl sm:text-4xl font-black text-[#0B3A4A]">{profile.title}</h1>

              <p className="flex items-center gap-1.5 text-sm text-[#45636F]">
                <Icon name="pin" className="h-4 w-4 shrink-0" />
                <span>{profile.location}</span>
              </p>

              <p className="max-w-2xl pt-1 text-sm leading-relaxed text-[#45636F]">{profile.desc}</p>
            </div>

            <div className="flex flex-wrap sm:flex-col gap-2 shrink-0 sm:w-48">
              {profile.phone && (
                <a
                  href={`tel:${profile.phone}`}
                  className="flex flex-1 sm:flex-none items-center justify-center gap-2 rounded-xl bg-[#0B3A4A] px-4 py-2.5 text-sm font-semibold text-[#fff] transition hover:bg-[#0E4A5E]"
                >
                  <Icon name="phone" className="h-4 w-4" />
                  Ara
                </a>
              )}
              {profile.wa && (
                <a
                  href={`https://wa.me/${profile.wa.replace(/\D/g, "")}`}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="flex flex-1 sm:flex-none items-center justify-center gap-2 rounded-xl border border-[#0B3A4A]/30 px-4 py-2.5 text-sm font-semibold text-[#0B3A4A] transition hover:bg-[#E8F0F3]"
                >
                  <Icon name="chat" className="h-4 w-4" />
                  WhatsApp
                </a>
              )}
              <a
                href={profile.mapUrl}
                target="_blank"
                rel="noopener noreferrer"
                className="flex flex-1 sm:flex-none items-center justify-center gap-2 rounded-xl border border-[#0B3A4A]/30 px-4 py-2.5 text-sm font-semibold text-[#0B3A4A] transition hover:bg-[#E8F0F3]"
              >
                <Icon name="pin" className="h-4 w-4" />
                Yol tarifi
              </a>
            </div>
          </div>

          {/* Patron Yetkisi Çubuğu */}
          {isOwner && (
            <div className="mt-5 flex flex-wrap items-center justify-between gap-3 rounded-xl bg-[#E8F0F3] p-3">
              <p className="text-sm text-[#0B3A4A]">Bu mekanın işletmecisisin. Bilgileri, menüyü ve etkinlikleri sen düzenlersin.</p>
              <div className="flex items-center gap-2">
                <button
                  type="button"
                  onClick={() => setEventOpen(true)}
                  className="rounded-lg bg-[#0B3A4A] px-3 py-1.5 text-sm font-semibold text-[#fff] hover:bg-[#0E4A5E]"
                >
                  Etkinlik ekle
                </button>
                <button
                  type="button"
                  onClick={() => setEditOpen(true)}
                  className="rounded-lg border border-[#0B3A4A]/30 px-3 py-1.5 text-sm font-semibold text-[#0B3A4A] hover:bg-[#FFFFFF]"
                >
                  Bilgileri düzenle
                </button>
              </div>
            </div>
          )}
        </section>

        {/* Sekme Butonları */}
        <div className="flex items-center gap-2 p-1.5 bg-white dark:bg-[#EAF2F5] rounded-2xl border border-slate-200 dark:border-slate-800 overflow-x-auto no-scrollbar  dark:shadow-none">
          {profile.menu.length > 0 && (
          <button
            type="button"
            onClick={() => setActiveTab("menu")}
            className={`flex-1 min-w-[100px] py-2 px-3 rounded-xl text-xs font-bold transition flex items-center justify-center gap-1.5 ${
              activeTab === "menu" ? "bg-[#0B3A4A] text-[#fff]" : "text-slate-600 dark:text-slate-400 hover:text-slate-900 dark:hover:text-white hover:bg-slate-100 dark:hover:bg-slate-800/60"
            }`}
          >
            <span>Menü ({profile.menu.length})</span>
          </button>
          )}
          {profile.photos.length > 0 && (
          <button
            type="button"
            onClick={() => setActiveTab("photos")}
            className={`flex-1 min-w-[100px] py-2 px-3 rounded-xl text-xs font-bold transition flex items-center justify-center gap-1.5 ${
              activeTab === "photos" ? "bg-[#0B3A4A] text-[#fff]" : "text-slate-600 dark:text-slate-400 hover:text-slate-900 dark:hover:text-white hover:bg-slate-100 dark:hover:bg-slate-800/60"
            }`}
          >
            <span>Fotoğraflar ({profile.photos.length})</span>
          </button>
          )}
          <button
            type="button"
            onClick={() => setActiveTab("events")}
            className={`flex-1 min-w-[100px] py-2 px-3 rounded-xl text-xs font-bold transition flex items-center justify-center gap-1.5 ${
              activeTab === "events" ? "bg-[#0B3A4A] text-[#fff]" : "text-slate-600 dark:text-slate-400 hover:text-slate-900 dark:hover:text-white hover:bg-slate-100 dark:hover:bg-slate-800/60"
            }`}
          >
            <span>Etkinlikler ({venueEvents.length})</span>
          </button>
          {checkinOn && (
          <button
            type="button"
            onClick={() => setActiveTab("swarm")}
            className={`flex-1 min-w-[100px] py-2 px-3 rounded-xl text-xs font-bold transition flex items-center justify-center gap-1.5 ${
              activeTab === "swarm" ? "bg-[#0B3A4A] text-[#fff]" : "text-slate-600 dark:text-slate-400 hover:text-slate-900 dark:hover:text-white hover:bg-slate-100 dark:hover:bg-slate-800/60"
            }`}
          >
            <span>Şu An Buradalar ({activeUsers.length})</span>
          </button>
          )}
        </div>

        {/* 1. SEKME: MENÜ BÖLÜMÜ */}
        {activeTab === "menu"&& (
          <section className="space-y-6">
            {groupedMenu.length === 0 ? (
              <div className="p-12 text-center bg-white dark:bg-[#F4F8FA] rounded-3xl border border-slate-200 dark:border-slate-800 text-slate-500 dark:text-slate-400 text-xs ">
                Mekan henüz menü kalemi eklemedi.
              </div>
            ) : (
              groupedMenu.map(([category, items]) => (
                <div key={category} className="space-y-3">
                  <h3 className="text-base font-black text-slate-900 dark:text-white font-display flex items-center gap-2">
                    <span className="w-2 h-2 rounded-full bg-amber-400"></span>
                    <span>{category}</span>
                  </h3>
                  <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                    {items.map((m) => (
                      <div
                        key={m.id}
                        className="p-3.5 rounded-2xl bg-white dark:bg-[#EAF2F5] border border-slate-200 dark:border-slate-800/80 hover:border-slate-300 dark:hover:border-slate-700 transition flex flex-col justify-between gap-2 "
                      >
                        <div className="flex items-start justify-between gap-2">
                          <h4 className="text-sm font-bold text-slate-900 dark:text-white">{m.name}</h4>
                          <span className="text-sm font-black tabular-nums text-amber-600 dark:text-amber-400 shrink-0">
                            {m.price}
                          </span>
                        </div>
                        {m.desc && (
                          <p className="text-xs text-slate-500 dark:text-slate-400 leading-relaxed">
                            {m.desc}
                          </p>
                        )}
                      </div>
                    ))}
                  </div>
                </div>
              ))
            )}
          </section>
        )}

        {/* 2. SEKME: FOTOĞRAFLAR / GALERİ */}
        {activeTab === "photos"&& (
          <section className="space-y-4">
            <div className="grid grid-cols-2 sm:grid-cols-3 gap-3">
              {profile.photos.map((url, i) => (
                <button
                  type="button"
                  key={i}
                  onClick={() => setSelectedPhoto(url)}
                  aria-label="Fotoğrafı büyüt"
                  className="block w-full aspect-4/3 rounded-2xl overflow-hidden bg-slate-900 border border-slate-800 hover:border-cyan-400/50 cursor-pointer transition group relative "
                >
                  {/* eslint-disable-next-line @next/next/no-img-element */}
                  <img
                    src={url}
                    alt={`${profile.title} mekan görseli ${i + 1}`}
                    className="w-full h-full object-cover group-hover:scale-105 transition duration-300"
                  />
                  <span aria-hidden="true" className="absolute inset-0 bg-black/30 opacity-0 group-hover:opacity-100 group-focus-visible:opacity-100 transition flex items-center justify-center text-[#fff] text-xs font-bold">
                     Büyüt
                  </span>
                </button>
              ))}
            </div>

            {profile.photos.length === 0 && (
              <div className="p-12 text-center bg-[#F4F8FA] rounded-3xl border border-slate-800 text-slate-400 text-xs">
                Mekan henüz fotoğraf yüklemedi.
              </div>
            )}
          </section>
        )}

        {/* 3. SEKME: MEKAN ETKİNLİKLERİ */}
        {activeTab === "events"&& (
          <section className="space-y-4">
            {isOwner && (
              <div className="flex justify-end">
                <button
                  type="button"
                  onClick={() => setEventOpen(true)}
                  className="px-4 py-2 rounded-xl hover: text-[#fff] font-bold text-xs transition flex items-center gap-2 bg-[#0B3A4A] hover:bg-[#0E4A5E] text-[#fff]"
                >
                  <span> Etkinlik Ekle</span>
                </button>
              </div>
            )}

            {venueEvents.length === 0 ? (
              <div className="p-12 text-center bg-[#F4F8FA] rounded-3xl border border-slate-800 text-slate-400 text-xs">
                Bu mekana ait planlanmış etkinlik bulunmuyor.
              </div>
            ) : (
              venueEvents.map((ev) => (
                <div
                  key={ev.id}
                  className="rounded-2xl p-4 sm:p-5 bg-[#FFFFFF] border border-[#D6E4EA] flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4"
                >
                  <div className="min-w-0 space-y-1.5">
                    <div className="flex items-center gap-2">
                      <span className="text-xs font-semibold px-2.5 py-0.5 rounded-full bg-[#E8F0F3] text-[#0B3A4A]">
                        {sentenceCase(ev.badge)}
                      </span>
                      <span className="inline-flex items-center gap-1 text-xs font-semibold text-[#B02E25]">
                        <Icon name="calendar" className="h-3.5 w-3.5" />
                        {ev.date}
                      </span>
                    </div>
                    <h4 className="font-display text-base sm:text-lg font-bold text-[#0B3A4A]">{ev.title}</h4>
                    <p className="text-sm leading-relaxed text-[#45636F]">{ev.desc}</p>
                  </div>

                  <div className="flex items-center gap-2 w-full sm:w-auto shrink-0">
                    {ev.wa && (
                      <a
                        href={`https://wa.me/${ev.wa.replace(/\D/g, "")}?text=${encodeURIComponent(
                          `Merhaba ${profile.title}, ${ev.title} için masa ayırtmak istiyorum.`
                        )}`}
                        target="_blank"
                        rel="noopener noreferrer"
                        className="flex-1 sm:flex-none px-4 py-2 rounded-full bg-[#0B3A4A] hover:bg-[#0E4A5E] text-[#fff] font-bold text-sm transition text-center"
                      >
                        Masa ayırt
                      </a>
                    )}
                    {isOwner && ev.id.startsWith("vev-") && (
                      <button
                        type="button"
                        onClick={() => {
                          deleteVenueEvent(ev.id);
                          refreshProfile();
                        }}
                        className="px-3 py-2 rounded-full border border-[#D6E4EA] text-[#B02E25] hover:bg-[#B02E25]/10 text-sm font-semibold transition"
                      >
                        Sil
                      </button>
                    )}
                  </div>
                </div>
              ))
            )}
          </section>
        )}

        {/* 4. SEKME: SWARM & CHECK-IN */}
        {activeTab === "swarm"&& checkinOn && (
          <section className="space-y-4">
            {/* Muhtar Kartı */}
            {mayor && (
              <div className="p-4 rounded-3xl bg-amber-50     border border-amber-200 dark:border-amber-500/30 flex items-center justify-between gap-3 ">
                <div className="flex items-center gap-3">
                  <div>
                    <div className="text-xs  tabular-nums font-bold text-amber-800 dark:text-amber-400">
                      Mekan Muhtarı (Mayor)
                    </div>
                    <Link
                      href={`/u/${mayor.handle}`}
                      className="text-sm font-black text-slate-900 dark:text-white hover:text-amber-700 dark:hover:text-amber-300 transition flex items-center gap-1.5"
                    >
                      <span>{mayor.displayName || mayor.handle}</span>
                      <span className="text-xs text-slate-500 dark:text-slate-400 tabular-nums">(@{mayor.handle})</span>
                    </Link>
                  </div>
                </div>
                <div className="text-right">
                  <span className="text-xs tabular-nums font-bold text-amber-700 dark:text-amber-300">
                    {mayor.checkInCount} check-in
                  </span>
                </div>
              </div>
            )}

            <div className="flex items-center justify-between">
              <h3 className="text-sm font-bold text-slate-900 dark:text-white flex items-center gap-2">
                <span className="w-2 h-2 rounded-full bg-emerald-500 dark:bg-emerald-400 animate-pulse"></span>
                <span>Şu An Mekanda Olanlar ({activeUsers.length})</span>
              </h3>
              <button
                type="button"
                onClick={() => setCheckInOpen(true)}
                className="px-3 py-1.5 rounded-xl bg-cyan-600 hover:bg-cyan-500 text-[#fff] font-bold text-xs transition  flex items-center gap-1"
              >
                <span> Check-in Yap</span>
              </button>
            </div>

            <div className="space-y-2">
              {activeUsers.length === 0 ? (
                <div className="p-8 text-center bg-white dark:bg-[#F4F8FA] rounded-3xl border border-slate-200 dark:border-slate-800 text-slate-500 dark:text-slate-400 text-xs ">
                  Şu an bu mekanda aktif check-in bulunmuyor. İlk sen ol!
                </div>
              ) : (
                activeUsers.map((u) => (
                  <div
                    key={u.id}
                    className="p-3 rounded-2xl bg-white dark:bg-[#EAF2F5] border border-slate-200 dark:border-slate-800 flex items-center justify-between gap-3 "
                  >
                    <Link
                      href={`/u/${u.handle}`}
                      className="flex items-center gap-2.5 min-w-0 hover:opacity-90 transition flex-1"
                    >
                      <span className="text-xl shrink-0 p-1 rounded-lg bg-slate-100 dark:bg-slate-800 border border-slate-200/80 dark:border-transparent">{avatarEmoji(u.avatar)}</span>
                      <div className="min-w-0 flex-1">
                        <div className="flex items-center gap-1.5 flex-wrap">
                          <span className="text-xs font-bold text-slate-900 dark:text-white truncate">
                            {u.displayName || u.handle}
                          </span>
                          <span className="text-xs text-slate-500 dark:text-slate-400 tabular-nums truncate">
                            @{u.handle}
                          </span>
                          <span className="text-xs text-cyan-700 dark:text-cyan-400 font-medium tabular-nums shrink-0">
                            • {formatTimeAtVenue(u.timestamp)}
                          </span>
                        </div>
                        {u.note && (
                          <p className="text-xs text-cyan-700 dark:text-cyan-300/90 truncate italic">
                            “{u.note}”
                          </p>
                        )}
                      </div>
                    </Link>
                    <Link
                      href={`/u/${u.handle}`}
                      className="text-xs font-bold text-cyan-700 dark:text-cyan-400 hover:text-cyan-800 dark:hover:text-cyan-300 px-2.5 py-1 rounded-lg bg-slate-100 dark:bg-slate-800 transition shrink-0"
                    >
                      Profili Gör →
                    </Link>
                  </div>
                ))
              )}
            </div>
          </section>
        )}
        {!isOwner && (!profile.ownerHandle || businessOn) && (
          <p className="border-t border-[#D6E4EA] pt-5 text-sm text-[#45636F]">
            Bu işletmenin sahibi misin?{" "}
            {!profile.ownerHandle && (
              <button type="button" onClick={() => setClaimOpen(true)} className="font-semibold text-[#0B3A4A] underline-offset-2 hover:underline">
                Yönetim yetkisi iste
              </button>
            )}
            {!profile.ownerHandle && businessOn && " · "}
            {businessOn && (
              <Link
                href={`/isletmeler?mekan=${encodeURIComponent(profile.itemId)}`}
                className="font-semibold text-[#0B3A4A] underline-offset-2 hover:underline"
              >
                Google Haritalar&apos;da da görün
              </Link>
            )}
          </p>
        )}
      </main>

      {/* Lightbox / Fotoğraf Büyütme Modalı */}
      {selectedPhoto && (
        <Modal onClose={() => setSelectedPhoto(null)} className="fixed inset-0 z-50 bg-black/90 backdrop-blur-md flex items-center justify-center p-4 cursor-pointer">
          <div className="relative max-w-3xl max-h-[90vh]">
            {/* eslint-disable-next-line @next/next/no-img-element */}
            <img
              src={selectedPhoto}
              alt="Büyütülmüş fotoğraf"
              className="max-w-full max-h-[85vh] object-contain rounded-2xl border border-slate-800 "
            />
            <button
              onClick={() => setSelectedPhoto(null)}
              className="absolute top-3 right-3 w-8 h-8 rounded-full bg-slate-900/80 text-white font-bold flex items-center justify-center"
            >
              ✕
            </button>
          </div>
        </Modal>
      )}

      {/* Modallar */}
      <EditVenueModal
        profile={profile}
        isOpen={editOpen}
        onClose={() => setEditOpen(false)}
        onSaved={refreshProfile}
      />

      <CreateVenueEventModal
        profile={profile}
        isOpen={eventOpen}
        onClose={() => setEventOpen(false)}
        onCreated={refreshProfile}
      />

      <ClaimVenueModal
        profile={profile}
        currentUser={me}
        isOpen={claimOpen}
        onClose={() => setClaimOpen(false)}
        onSubmitted={refreshProfile}
      />

      {checkInOpen && (
        <CheckInModal
          item={item}
          currentUser={me}
          onClose={() => setCheckInOpen(false)}
          onUpdate={refreshProfile}
        />
      )}
    </div>
    </div>
    <NotificationsModal
      isOpen={notifOpen}
      onClose={() => setNotifOpen(false)}
      onNavigateFilter={(f) => router.push(TAB_PATHS[tabForFilter(f)])}
    />
    </>
  );
}

/** "CANLI MAÇ YAYINI" → "Canlı maç yayını" (Türkçe harflerle). */
function sentenceCase(t: string): string {
  const l = t.trim().toLocaleLowerCase("tr-TR");
  return l.replace(/\p{L}/u, (c) => c.toLocaleUpperCase("tr-TR"));
}
