"use client";

import { useEffect, useState } from "react";
import {
  getNotifications,
  markAllAsRead,
  markAsRead,
  clearNotifications,
  type AppNotification,
  type NotificationType,
} from "@/lib/notifications";
import { formatTimeAgo } from "@/lib/checkin";
import { useRouter } from "next/navigation";
import { FEED_FILTERS, type FeedFilter } from "@/lib/types";

import { Modal } from "@/components/Modal";
import { askConfirm } from "@/lib/dialog";
export function NotificationsModal({
  isOpen,
  onClose,
  onNavigateFilter,
}: {
  isOpen: boolean;
  onClose: () => void;
  onNavigateFilter?: (filter: FeedFilter) => void;
}) {
  const router = useRouter();
  const [notifications, setNotifications] = useState<AppNotification[]>([]);
  const [filterType, setFilterType] = useState<"all" | NotificationType>("all");

  const refresh = () => {
    setNotifications(getNotifications());
  };

  useEffect(() => {
    if (!isOpen) return;
    const timer = setTimeout(() => {
      refresh();
    }, 0);
    return () => clearTimeout(timer);
  }, [isOpen]);

  if (!isOpen) return null;

  const filtered = filterType === "all"
    ? notifications
    : notifications.filter((n) => n.type === filterType);

  const unreadCount = notifications.filter((n) => !n.read).length;

  const handleClickItem = (notif: AppNotification) => {
    markAsRead(notif.id);
    refresh();

    const target = notif.actionUrl?.trim();
    if (!target) return;
    onClose();
    // Adres ise oraya git; sekme/filtre adıysa o sekmeyi aç.
    if (/^https?:\/\//.test(target)) window.open(target, "_blank", "noopener,noreferrer");
    else if (target.startsWith("/")) router.push(target);
    else if ((FEED_FILTERS as readonly string[]).includes(target) && onNavigateFilter) onNavigateFilter(target as FeedFilter);
    else router.push("/");
  };

  const handleMarkAll = () => {
    markAllAsRead();
    refresh();
  };

  const handleClearAll = async () => {
    if ((await askConfirm("Tüm bildirimleri silmek istediğinize emin misiniz?", { confirmLabel: "Hepsini sil", danger: true }))) {
      clearNotifications();
      refresh();
    }
  };

  return (
    <Modal onClose={onClose} className="fixed inset-0 z-50 bg-slate-950/80 backdrop-blur-md flex items-center justify-center p-3 sm:p-4 animate-in fade-in duration-200">
      <div className="bg-[#EAF2F5] border border-cyan-500/30 rounded-3xl max-w-lg w-full p-5 sm:p-6  relative max-h-[88vh] flex flex-col">
        {/* Kapat butonu */}
        <button
          onClick={onClose}
          className="absolute top-4 right-4 w-8 h-8 rounded-full bg-slate-800 text-slate-400 hover:text-white flex items-center justify-center transition"
          title="Kapat"
        >
          ✕
        </button>

        {/* Başlık Alanı */}
        <div className="flex items-center justify-between gap-3 mb-4 pr-8">
          <div className="flex items-center gap-2">
            <div>
              <h3 className="text-lg font-black text-white font-display flex items-center gap-2">
                <span>Bildirimler</span>
                {unreadCount > 0 ? (
                  <span className="text-xs px-2 py-0.5 rounded-full bg-rose-700 text-[#fff] font-bold">
                    {unreadCount} yeni
                  </span>
                ) : notifications.length > 0 ? (
                  <span className="text-xs px-2 py-0.5 rounded-full bg-slate-800 text-slate-700 font-bold">
                    Hepsi okundu
                  </span>
                ) : null}
              </h3>
              <p className="text-xs text-slate-400">İşlemlerine ve şehre dair bildirimler</p>
            </div>
          </div>
        </div>

        {/* Aksiyon Barı (Tümünü Oku / Temizle) */}
        <div className="flex items-center justify-between gap-2 pb-3 border-b border-slate-800/80 text-xs">
          {/* Tip Filtreleri */}
          <div className="flex items-center gap-1 overflow-x-auto py-1">
            <button
              onClick={() => setFilterType("all")}
              className={`px-2.5 py-1 rounded-lg text-xs font-bold transition whitespace-nowrap ${
                filterType === "all"
                  ? "bg-rose-600 text-[#fff]"
                  : "bg-slate-900 text-slate-400 hover:text-white"
              }`}
            >
              Tümü
            </button>
            <button
              onClick={() => setFilterType("match")}
              className={`px-2.5 py-1 rounded-lg text-xs font-bold transition whitespace-nowrap ${
                filterType === "match"
                  ? "bg-amber-600 text-white"
                  : "bg-slate-900 text-slate-400 hover:text-white"
              }`}
            >
               Masa & Oyun
            </button>
            <button
              onClick={() => setFilterType("mayor")}
              className={`px-2.5 py-1 rounded-lg text-xs font-bold transition whitespace-nowrap ${
                filterType === "mayor"
                  ? "bg-cyan-600 text-[#fff]"
                  : "bg-slate-900 text-slate-400 hover:text-white"
              }`}
            >
               Swarm
            </button>
            <button
              onClick={() => setFilterType("city")}
              className={`px-2.5 py-1 rounded-lg text-xs font-bold transition whitespace-nowrap ${
                filterType === "city"
                  ? "bg-emerald-600 text-[#fff]"
                  : "bg-slate-900 text-slate-400 hover:text-white"
              }`}
            >
               Şehir
            </button>
          </div>

          <div className="flex items-center gap-1.5 shrink-0 pl-1">
            {unreadCount > 0 && (
              <button
                onClick={handleMarkAll}
                className="text-xs font-bold text-cyan-200 hover:text-cyan-200 transition whitespace-nowrap"
                title="Tümünü Okundu Say"
              >
                ✓ Tümünü Oku
              </button>
            )}
            {notifications.length > 0 && (
              <button
                onClick={handleClearAll}
                className="text-xs text-slate-500 hover:text-rose-400 transition"
                title="Tüm Bildirimleri Sil"
              >
                
              </button>
            )}
          </div>
        </div>

        {/* Bildirim Listesi */}
        <div className="flex-1 overflow-y-auto space-y-2.5 my-3 pr-1">
          {filtered.length === 0 ? (
            <div className="py-12 text-center text-slate-500 text-xs">
              {filterType === "all"
                ? "Henüz yeni bir bildirim yok."
                : "Bu kategoride bildirim bulunmuyor."}
            </div>
          ) : (
            filtered.map((notif) => (
              <div
                key={notif.id}
                role="button"
                tabIndex={0}
                onClick={() => handleClickItem(notif)}
                onKeyDown={(e) => {
                  if (e.key === "Enter" || e.key === " ") {
                    e.preventDefault();
                    handleClickItem(notif);
                  }
                }}
                className={`p-3.5 rounded-2xl border transition cursor-pointer flex items-start gap-3 relative group ${
                  notif.read
                    ? "bg-[#F4F8FA]/70 border-slate-800/80 hover:border-slate-700 opacity-80 hover:opacity-100"
                    : "bg-[#FFFFFF] border-cyan-500/40 hover:border-cyan-400  "
                }`}
              >
                {/* Okunmadı Noktası */}
                {!notif.read && (
                  <span className="absolute top-3.5 right-3.5 w-2 h-2 rounded-full bg-rose-500 animate-ping"></span>
                )}

                {/* İkon */}
                <div className="w-9 h-9 rounded-xl bg-slate-900 border border-slate-800 flex items-center justify-center text-lg shrink-0 group-hover:scale-105 transition ">
                  {notif.icon || ""}
                </div>

                {/* İçerik */}
                <div className="flex-1 min-w-0 pr-3">
                  <div className="flex items-center gap-2 mb-0.5">
                    <span className="text-xs font-bold text-white truncate group-hover:text-cyan-200 transition">
                      {notif.title}
                    </span>
                    {notif.badge && (
                      <span className="text-xs tabular-nums font-bold px-1.5 py-0.2 rounded-full bg-slate-800 text-slate-300 border border-slate-700 shrink-0">
                        {notif.badge}
                      </span>
                    )}
                  </div>
                  <p className="text-xs text-slate-300 leading-relaxed break-words">
                    {notif.message}
                  </p>
                  <div className="flex items-center justify-between gap-2 mt-1.5 pt-1.5 border-t border-slate-800/50">
                    <span className="text-xs text-slate-400 tabular-nums">
                      {formatTimeAgo(notif.timestamp)}
                    </span>
                    {notif.actionUrl && (
                      <span className="text-xs font-semibold text-[#0B3A4A] group-hover:underline">Görüntüle</span>
                    )}
                  </div>
                </div>
              </div>
            ))
          )}
        </div>

        {/* Alt Kısım */}
        <div className="pt-2 border-t border-slate-800/80 flex items-center justify-between text-xs text-slate-400">
          <span>SinopCepte Bildirimler</span>
          <button
            onClick={onClose}
            className="text-xs font-bold text-white hover:text-rose-400 transition"
          >
            Tamam
          </button>
        </div>
      </div>
    </Modal>
  );
}
