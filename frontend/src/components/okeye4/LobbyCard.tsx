"use client";

import { useEffect, useMemo, useState } from "react";
import Link from "next/link";
import {
  CATEGORY_INFO,
  formatTimeRemaining,
  getMyRequestId,
  type Lobby,
} from "@/lib/okeye4";
import type { AuthUser } from "@/lib/types";
import { venueHref } from "@/lib/venue-profile";
import { Icon } from "../icons";
import { avatarEmoji } from "@/lib/avatars";

export function LobbyCard({
  lobby,
  currentUser,
  onApply,
  onManage,
}: {
  lobby: Lobby;
  currentUser?: AuthUser | null;
  onApply: (lobby: Lobby) => void;
  onManage: (lobby: Lobby) => void;
}) {
  const [mounted, setMounted] = useState(false);
  const [asGuestView, setAsGuestView] = useState(false);

  useEffect(() => {
    const timer = setTimeout(() => setMounted(true), 0);
    return () => clearTimeout(timer);
  }, []);

  const cat = CATEGORY_INFO[lobby.category];

  const timeInfo = useMemo(
    () => formatTimeRemaining(lobby.createdAt, lobby.expiresInMinutes),
    [lobby.createdAt, lobby.expiresInMinutes]
  );

  const myReqId = mounted ? getMyRequestId(lobby.id) : null;
  const myReq = myReqId ? lobby.requests.find((r) => r.id === myReqId) : null;

  const pendingCount = lobby.requests.filter((r) => r.status === "pending").length;

  // Mevcut kullanıcının masa sahibi olup olmadığını kontrol et
  const localSavedHandle = mounted && typeof window !== "undefined" ? localStorage.getItem("sinopcepte_my_handle") || "" : "";
  const currentHandle = (currentUser?.handle || currentUser?.username || localSavedHandle)
    .toLowerCase()
    .replace(/^@/, "");

  const hostHandle = (lobby.host.handle || "").toLowerCase().replace(/^@/, "");
  const isActualHost = Boolean(currentHandle && currentHandle === hostHandle);
  const isAdmin = Boolean(currentUser?.roles?.includes("ADMIN"));
  // Kullanıcı ilan sahibi veya Admin ise yönetici sayılır
  const isHost = (isActualHost || isAdmin) && !asGuestView;

  // Masa sandalyeleri dizisi
  const seats = useMemo(() => {
    const list: { type: "host" | "filled" | "empty"; label: string; avatar?: string; handle?: string }[] = [];
    list.push({ type: "host", label: `@${lobby.host.handle} (Masa Sahibi)`, avatar: lobby.host.avatar, handle: lobby.host.handle });
    const approved = lobby.requests.filter((r) => r.status === "accepted");
    approved.forEach((r) => {
      list.push({ type: "filled", label: `@${r.user.handle} (Katılımcı)`, avatar: r.user.avatar, handle: r.user.handle });
    });
    while (list.length < lobby.currentCount) {
      list.push({ type: "filled", label: "Katılımcı", avatar: "" });
    }
    for (let i = 0; i < lobby.neededCount; i++) {
      list.push({ type: "empty", label: "Aranıyor" });
    }
    return list;
  }, [lobby]);

  return (
    <article className="rounded-xl p-4 sm:p-5 bg-[#FFFFFF] border border-slate-800/80 hover:border-slate-700 transition relative overflow-hidden group">
      {/* Üst Kategori ve Durum Şeridi */}
      <div className="flex items-center justify-between gap-2 mb-3">
        <div className="flex items-center gap-1.5 flex-wrap">
          <span className={`text-xs sm:text-xs font-bold px-2.5 py-0.5 rounded-full border ${cat.badgeClass} flex items-center gap-1`}>
            <span>{cat.label}</span>
          </span>

          <Link
            href={venueHref(lobby.venue)}
            className="text-xs tabular-nums text-slate-300 hover:text-amber-200 hover:underline bg-slate-900/80 px-2 py-0.5 rounded-full border border-slate-800 transition"
            title={`${lobby.venue} mekan profili ve menüsü`}
          >
             {lobby.venue}
          </Link>
        </div>

        <div className="flex items-center gap-1.5 shrink-0">
          <span
            className={`text-xs tabular-nums font-bold px-2 py-0.5 rounded-full border flex items-center gap-1 ${
              timeInfo.isUrgent
                ? "bg-rose-500/20 text-rose-300 border-rose-500/40 animate-pulse"
                : "bg-slate-800 text-slate-300 border-slate-700"
            }`}
          >
            <span>{timeInfo.text}</span>
          </span>
        </div>
      </div>

      {/* İlan Başlığı */}
      <h3 className="text-sm sm:text-base font-black text-white group-hover:text-rose-400 transition leading-snug">
        {lobby.title}
      </h3>

      {/* Masa Notu / Host Mesajı */}
      <div className="mt-2.5 p-3 rounded-2xl bg-[#F4F8FA] border border-slate-800/90 text-xs text-slate-300 relative">
        <div className="flex items-center gap-2 mb-1">
          <Link
            href={`/u/${lobby.host.handle}`}
            className="flex items-center gap-1.5 hover:opacity-90 group/host"
            title={`@${lobby.host.handle} profilini görüntüle`}
          >
            <span className="text-base group-hover/host:scale-110 transition">{avatarEmoji(lobby.host.avatar)}</span>
            <span className="font-bold text-white text-xs group-hover/host:text-amber-300 group-hover/host:underline transition">
              @{lobby.host.handle}
            </span>
          </Link>
          <span className="text-xs text-amber-200 tabular-nums"> Masa Sahibi</span>
          {isActualHost && (
            <span className="text-xs tabular-nums px-1.5 py-0.2 rounded-full bg-emerald-500/20 text-emerald-200 border border-emerald-500/40">
              Senin İlanın
            </span>
          )}
          {lobby.locationDetails && (
            <span className="text-xs text-slate-400 truncate ml-auto">
              ({lobby.locationDetails})
            </span>
          )}
        </div>
        <p className="text-slate-300 text-xs sm:text-xs italic leading-relaxed">
          &ldquo;{lobby.note}&rdquo;
        </p>
      </div>

      {/* Masa Düzeni / Sandalye Görünümü */}
      <div className="mt-3.5 pt-3 border-t border-slate-800/80 flex items-center justify-between gap-2">
        <div className="flex items-center gap-2">
          <span className="text-sm text-[#45636F]">Masa</span>
          <div className="flex items-center gap-1">
            {seats.map((s, idx) =>
              s.handle ? (
                <Link
                  key={idx}
                  href={`/u/${s.handle}`}
                  className={`flex h-8 w-8 items-center justify-center rounded-full text-sm font-semibold transition ${
                    s.type === "host"
                      ? "bg-[#0B3A4A] text-[#fff] hover:bg-[#0E4A5E]"
                      : "bg-[#E8F0F3] text-[#0B3A4A] hover:bg-[#D6E4EA]"
                  }`}
                  title={`@${s.handle}${s.type === "host" ? " (masa sahibi)" : ""}`}
                  aria-label={`@${s.handle} profilini gör`}
                >
                  {s.handle.replace(/^@/, "").charAt(0).toLocaleUpperCase("tr-TR")}
                </Link>
              ) : (
                <span
                  key={idx}
                  className={`flex h-8 w-8 items-center justify-center rounded-full text-sm ${
                    s.type === "empty"
                      ? "border border-dashed border-[#86A3AF] text-[#86A3AF]"
                      : "bg-[#E8F0F3] text-[#0B3A4A]"
                  }`}
                  title={s.label}
                  aria-label={s.type === "empty" ? "Boş koltuk" : "Katılımcı"}
                >
                  {s.type === "empty" ? null : <Icon name="user" className="h-4 w-4" />}
                </span>
              )
            )}
          </div>
          <span className="text-sm tabular-nums text-[#45636F]">
            {lobby.currentCount}/{lobby.totalCount}
          </span>
        </div>

        {/* Doluluk Durum Rozeti */}
        <div>
          {lobby.status === "filled" ? (
            <span className="text-xs font-bold px-2 py-0.5 rounded-full bg-purple-500/20 text-purple-200 border border-purple-500/40">
               Masa Doldu
            </span>
          ) : (
            <span className="text-xs font-bold px-2 py-0.5 rounded-full bg-emerald-500/20 text-emerald-200 border border-emerald-500/40 flex items-center gap-1">
              <span className="w-1.5 h-1.5 rounded-full bg-emerald-400 animate-ping"></span>
              <span>{lobby.neededCount} Kişi Lazım</span>
            </span>
          )}
        </div>
      </div>

      {/* Kullanıcı Katılım / Durum Alanı */}
      <div className="mt-3.5 pt-3 border-t border-slate-800/80">
        {/* İlanı açan kişi veya Admin: Masayı Yönet butonu çıkar */}
        {isHost ? (
          <div className="flex items-center justify-between gap-2">
            <button
              type="button"
              onClick={() => onManage(lobby)}
              className="flex-1 py-2.5 px-4 rounded-xl bg-[#0B3A4A] hover:opacity-95 text-[#fff] font-bold text-xs transition flex items-center justify-center gap-2  "
            >
              <span>{isAdmin && !isActualHost ? "Admin: Masayı Yönet" : "Masayı Yönet"}</span>
              {pendingCount > 0 ? (
                <span className="px-2 py-0.5 rounded-full bg-[#FFFFFF] text-rose-600 text-xs font-black animate-pulse">
                  {pendingCount} Yeni İstek
                </span>
              ) : (
                <span className="text-xs tabular-nums opacity-80">
                  {isAdmin && !isActualHost ? "(Admin Yetkisi)" : "(Masa Sahibi Sensin)"}
                </span>
              )}
            </button>
          </div>
        ) : myReq && myReq.status === "accepted" ? (
          <div className="p-3 rounded-2xl bg-emerald-950/40 border border-emerald-500/40 flex flex-col sm:flex-row items-center justify-between gap-2.5">
            <div className="flex items-center gap-2">
              <div>
                <p className="text-xs font-bold text-emerald-200">
                  Tebrikler! Masaya Kabul Edildin
                </p>
                <p className="text-xs text-slate-300">
                  Masa sahibi @{lobby.host.handle} seni bekliyor.
                </p>
              </div>
            </div>
            <div className="flex items-center gap-1.5 w-full sm:w-auto">
              {lobby.host.wa && (
                <a
                  href={`https://wa.me/${lobby.host.wa}?text=${encodeURIComponent(
                    `Selam @${lobby.host.handle}, SinopCepte'den onayladığın ${lobby.title} için geliyorum!`
                  )}`}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="flex-1 sm:flex-none px-3 py-1.5 rounded-xl hover: font-bold text-xs transition flex items-center justify-center gap-1 border border-[#0B3A4A]/30 bg-[#FFFFFF] text-[#0B3A4A] hover:bg-[#E8F0F3]"
                >
                  <span> WhatsApp</span>
                </a>
              )}
              {lobby.host.phone && (
                <a
                  href={`tel:${lobby.host.phone}`}
                  className="px-3 py-1.5 rounded-xl bg-slate-800 hover:bg-slate-700 text-white font-bold text-xs transition flex items-center justify-center gap-1"
                >
                  <span> Ara</span>
                </a>
              )}
            </div>
          </div>
        ) : myReq && myReq.status === "pending" ? (
          <div className="p-2.5 rounded-xl bg-amber-950/30 border border-amber-500/40 flex items-center justify-between text-xs text-amber-200">
            <div className="flex items-center gap-2">
              <span className="w-2 h-2 rounded-full bg-amber-400 animate-ping"></span>
              <span>Katılım talebin masa sahibine iletildi, onay bekleniyor...</span>
            </div>
          </div>
        ) : lobby.status === "open" ? (
          <div className="flex items-center gap-2">
            <button
              type="button"
              onClick={() => onApply(lobby)}
              className="flex-1 py-2.5 px-4 rounded-xl hover: text-[#fff] font-bold text-xs transition flex items-center justify-center gap-2 bg-[#0B3A4A] hover:bg-[#0E4A5E] text-[#fff]"
            >
              <span> Gelebilir miyim?</span>
              <span className="text-xs tabular-nums opacity-80">(Katılım İsteği Gönder)</span>
            </button>
          </div>
        ) : (
          <div className="p-2.5 rounded-xl bg-slate-900/60 border border-slate-800 text-center text-xs text-slate-400">
            Bu masa doldu veya süresi bitti.
          </div>
        )}

        {/* Alt bilgi şeridi */}
        <div className="flex items-center justify-between text-xs text-slate-400 tabular-nums mt-2.5">
          <span>İlan #{lobby.id.slice(-4)}</span>
          {isActualHost && (
            <button
              type="button"
              onClick={() => setAsGuestView((prev) => !prev)}
              className="hover:text-amber-200 transition underline underline-offset-2 text-slate-400"
            >
              {asGuestView ? "Yönetici Görünümüne Dön" : "Misafir Gözüyle Önizle"}
            </button>
          )}
        </div>
      </div>
    </article>
  );
}
