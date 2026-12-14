"use client";

import { useEffect, useState } from "react";
import Link from "next/link";
import { buildAdminPayload, EMPTY_ADMIN_FORM, resetAfterSave, type AdminForm } from "@/lib/admin";
import { ApiError, createEvent, createItem, deleteEvent, deleteItem } from "@/lib/client-api";
import type { Item, LiveEvent } from "@/lib/types";
import { sortEventsNewestFirst } from "@/lib/feed";
import { avatarEmoji } from "@/lib/avatars";
import {
  fetchAdminConfessions,
  adminToggleHideConfession,
  adminDeleteConfession,
  type Confession,
} from "@/lib/confessions";
import {
  getVenueClaims,
  updateVenueClaim,
  assignVenueOwner,
  getVenueProfile,
  type VenueClaimRequest,
  VENUE_UPDATED_EVENT,
} from "@/lib/venue-profile";
import { AdminFeaturesTab } from "./AdminFeaturesTab";
import { AdminBusinessTab } from "./AdminBusinessTab";

import { Modal } from "@/components/Modal";
// Legacy "YÖNETİM PANELİ MODALI" (index.html:336-391) + saveAdminItem/deleteLiveEvent/deleteAdminItem.
// localStorage yerine /api/admin/*; her değişiklikten sonra sunucu verisi yenilenir.

const INPUT = "w-full bg-[#F4F8FA] border border-slate-800 rounded-xl p-2.5 text-white";

function formatTurkishEventDateTime(isoStr: string): string {
  if (!isoStr) return "";
  const d = new Date(isoStr);
  if (isNaN(d.getTime())) return isoStr;

  const now = new Date();
  const isToday =
    d.getFullYear() === now.getFullYear() &&
    d.getMonth() === now.getMonth() &&
    d.getDate() === now.getDate();

  const tomorrow = new Date(now);
  tomorrow.setDate(tomorrow.getDate() + 1);
  const isTomorrow =
    d.getFullYear() === tomorrow.getFullYear() &&
    d.getMonth() === tomorrow.getMonth() &&
    d.getDate() === tomorrow.getDate();

  const hours = String(d.getHours()).padStart(2, "0");
  const minutes = String(d.getMinutes()).padStart(2, "0");
  const timeStr = `${hours}:${minutes}`;

  if (isToday) return `Bugün • ${timeStr}`;
  if (isTomorrow) return `Yarın • ${timeStr}`;

  const months = [
    "Ocak", "Şubat", "Mart", "Nisan", "Mayıs", "Haziran",
    "Temmuz", "Ağustos", "Eylül", "Ekim", "Kasım", "Aralık"
  ];
  return `${d.getDate()} ${months[d.getMonth()]} • ${timeStr}`;
}

export interface AdminUserItem {
  id: number;
  username: string;
  email: string | null;
  phone: string | null;
  role: string;
  avatar: string;
  bio: string | null;
  instagram: string | null;
  badgesJson: string;
  checkinVisibility: string;
  anonymousMode: boolean;
  createdAt: string;
  checkinCount: number;
  lobbyCount: number;
  confessionCount: number;
  ownedVenues: string[];
}

export function AdminPanelModal({
  events,
  items,
  onClose,
  onChanged,
  onUnauthorized,
}: {
  events: readonly LiveEvent[];
  items: readonly Item[];
  onClose: () => void;
  onChanged: () => void;
  onUnauthorized: () => void;
}) {
  const [activeTab, setActiveTab] = useState<"catalog" | "claims" | "confessions" | "users" | "features" | "business">("catalog");
  const [form, setForm] = useState<AdminForm>(EMPTY_ADMIN_FORM);
  const [busy, setBusy] = useState(false);
  const [rawDateTime, setRawDateTime] = useState("");

  const registeredVenues = items.filter((i) => i.category === "mekan" || i.id.startsWith("m-"));
  const otherItems = items.filter((i) => i.category !== "mekan" && !i.id.startsWith("m-"));

  // Sahiplik & Talepler State
  const [claims, setClaims] = useState<VenueClaimRequest[]>([]);
  const [selectedItemId, setSelectedItemId] = useState(items[0]?.id || "");
  const [assignHandle, setAssignHandle] = useState("");

  // İtiraflar Moderasyon State
  const [adminConfessions, setAdminConfessions] = useState<Confession[]>([]);
  const [loadingConfessions, setLoadingConfessions] = useState(false);

  // Kullanıcılar State
  const [adminUsers, setAdminUsers] = useState<AdminUserItem[]>([]);
  const [loadingUsers, setLoadingUsers] = useState(false);
  const [userSearchQuery, setUserSearchQuery] = useState("");

  const loadUsers = async () => {
    setLoadingUsers(true);
    try {
      const res = await fetch("/api/admin/users");
      if (res.ok) {
        const data = await res.json();
        setAdminUsers(data);
      }
    } catch (e) {
      console.error("fetchAdminUsers error:", e);
    } finally {
      setLoadingUsers(false);
    }
  };

  const loadConfessions = async () => {
    setLoadingConfessions(true);
    try {
      const res = await fetchAdminConfessions();
      setAdminConfessions(res);
    } catch (e) {
      console.error("fetchAdminConfessions error:", e);
    } finally {
      setLoadingConfessions(false);
    }
  };

  const handleToggleHideConfession = async (id: string) => {
    try {
      const updated = await adminToggleHideConfession(id);
      setAdminConfessions((prev) => prev.map((c) => (c.id === updated.id ? updated : c)));
      onChanged();
    } catch {
      alert("İtiraf gizleme durumu güncellenemedi.");
    }
  };

  const handleDeleteConfession = async (id: string) => {
    const ok = window.confirm("Bu itirafı kalıcı olarak silmek istediğinize emin misiniz?");
    if (!ok) return;
    try {
      await adminDeleteConfession(id);
      setAdminConfessions((prev) => prev.filter((c) => c.id !== id));
      onChanged();
    } catch {
      alert("İtiraf silinemedi.");
    }
  };

  const refreshClaims = () => {
    setClaims(getVenueClaims());
  };

  useEffect(() => {
    const timer = setTimeout(() => {
      refreshClaims();
    }, 0);
    const onUpdate = () => refreshClaims();
    window.addEventListener(VENUE_UPDATED_EVENT, onUpdate);
    return () => {
      clearTimeout(timer);
      window.removeEventListener(VENUE_UPDATED_EVENT, onUpdate);
    };
  }, []);

  const set = (k: keyof AdminForm) => (e: React.ChangeEvent<HTMLInputElement | HTMLSelectElement>) =>
    setForm((f) => ({ ...f, [k]: e.target.value }));

  const fail = (e: unknown) => {
    if (e instanceof ApiError && (e.status === 401 || e.status === 403)) {
      alert("Oturum süresi doldu, lütfen tekrar giriş yapın.");
      onUnauthorized();
      return;
    }
    alert("İşlem başarısız oldu. Lütfen tekrar deneyin.");
  };

  const save = async () => {
    const payload = buildAdminPayload(form);
    if (payload.kind === "invalid") {
      alert(payload.message);
      return;
    }
    setBusy(true);
    try {
      if (payload.kind === "event") await createEvent(payload.data);
      else await createItem(payload.data);
      onChanged();
      setForm(resetAfterSave(form));
      setRawDateTime("");
      alert("Kayıt başarıyla eklendi ve akışa verildi!");
    } catch (e) {
      fail(e);
    } finally {
      setBusy(false);
    }
  };

  const removeEvent = async (id: string) => {
    if (!confirm("Bu etkinliği silmek istediğinize emin misiniz?")) return;
    try {
      await deleteEvent(id);
      onChanged();
    } catch (e) {
      fail(e);
    }
  };

  const removeItem = async (id: string) => {
    if (!confirm("Silmek istediğinize emin misiniz?")) return;
    try {
      await deleteItem(id);
      onChanged();
    } catch (e) {
      fail(e);
    }
  };

  const handleClaimAction = (claimId: string, status: "APPROVED" | "REJECTED") => {
    updateVenueClaim(claimId, status);
    refreshClaims();
    onChanged();
  };

  const handleAssignOwner = () => {
    if (!selectedItemId || !assignHandle.trim()) return;
    assignVenueOwner(selectedItemId, assignHandle.trim());
    setAssignHandle("");
    refreshClaims();
    alert("Mekan patronu başarıyla atandı!");
    onChanged();
  };

  const handleRemoveOwner = (itemId: string) => {
    assignVenueOwner(itemId, null);
    refreshClaims();
    onChanged();
  };

  const pendingClaims = claims.filter((c) => c.status === "PENDING");

  return (
    <Modal onClose={onClose} className="fixed inset-0 z-50 bg-black/85 backdrop-blur-xs flex items-center justify-center p-4 overflow-y-auto">
      <div className="bg-[#FFFFFF] border border-slate-800 rounded-3xl max-w-2xl w-full p-6 space-y-5 max-h-[90vh] overflow-y-auto">
        <div className="flex justify-between items-center pb-3 border-b border-slate-800">
          <div>
            <h3 className="font-bold text-lg text-white">SinopCepte Yönetim Paneli</h3>
            <p className="text-[11px] text-slate-400 font-mono">Yetkili Yönetici: @aykut & @oguzhan</p>
          </div>
          <button type="button" onClick={onClose} className="text-slate-400 hover:text-white text-lg" aria-label="Kapat">
            ✕
          </button>
        </div>

        {/* Panel Sekmeleri */}
        <div className="flex gap-2 p-1 bg-slate-900/90 rounded-2xl border border-slate-800">
          <button
            type="button"
            onClick={() => setActiveTab("catalog")}
            className={`flex-1 py-2 px-3 rounded-xl text-xs font-bold transition flex items-center justify-center gap-1.5 ${
              activeTab === "catalog" ? "bg-rose-600 text-[#fff] shadow" : "text-slate-400 hover:text-white"
            }`}
          >
            <span>⚡ İçerik & Akış</span>
          </button>
          <button
            type="button"
            onClick={() => setActiveTab("claims")}
            className={`flex-1 py-2 px-3 rounded-xl text-xs font-bold transition flex items-center justify-center gap-1.5 ${
              activeTab === "claims" ? "bg-amber-500 text-slate-950 shadow" : "text-slate-400 hover:text-white"
            }`}
          >
            <span>🏪 Mekan Patronları</span>
            {pendingClaims.length > 0 && (
              <span className="px-1.5 py-0.2 rounded-full bg-rose-600 text-[#fff] text-[10px] font-mono font-bold animate-pulse">
                {pendingClaims.length}
              </span>
            )}
          </button>
          <button
            type="button"
            onClick={() => {
              setActiveTab("confessions");
              loadConfessions();
            }}
            className={`flex-1 py-2 px-3 rounded-xl text-xs font-bold transition flex items-center justify-center gap-1.5 ${
              activeTab === "confessions" ? "bg-indigo-600 text-[#fff] shadow" : "text-slate-400 hover:text-white"
            }`}
          >
            <span>🤫 İtiraflar</span>
          </button>
          <button
            type="button"
            onClick={() => {
              setActiveTab("users");
              loadUsers();
            }}
            className={`flex-1 py-2 px-3 rounded-xl text-xs font-bold transition flex items-center justify-center gap-1.5 ${
              activeTab === "users" ? "bg-cyan-600 text-[#fff] shadow" : "text-slate-400 hover:text-white"
            }`}
          >
            <span>👥 Kullanıcılar ({adminUsers.length || "46+"})</span>
          </button>
          <button
            type="button"
            onClick={() => setActiveTab("features")}
            className={`flex-1 py-2 px-3 rounded-xl text-xs font-bold transition flex items-center justify-center gap-1.5 ${
              activeTab === "features" ? "bg-emerald-600 text-[#fff] shadow" : "text-slate-400 hover:text-white"
            }`}
          >
            <span>🚦 Özellikler</span>
          </button>
          <button
            type="button"
            onClick={() => setActiveTab("business")}
            className={`flex-1 py-2 px-3 rounded-xl text-xs font-bold transition flex items-center justify-center gap-1.5 ${
              activeTab === "business" ? "bg-teal-600 text-[#fff] shadow" : "text-slate-400 hover:text-white"
            }`}
          >
            <span>🏪 İşletmeler</span>
          </button>
        </div>

        {activeTab === "features" ? (
          <AdminFeaturesTab />
        ) : activeTab === "business" ? (
          <AdminBusinessTab />
        ) : activeTab === "catalog" ? (
          <>
            <div className="space-y-4 text-xs font-mono">
              <h4 className="font-bold text-rose-400">+ Yeni Kayıt Ekle (Etkinlik veya İşletme)</h4>
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                <div>
                  <label className="block text-slate-400 mb-1" htmlFor="adminTitle">Başlık / Etkinlik Adı</label>
                  <input id="adminTitle" type="text" value={form.title} onChange={set("title")} placeholder="Örn: Galatasaray - Amed Maçı veya DJ Burkay" className={INPUT} />
                </div>
                <div>
                  <label className="block text-slate-400 mb-1" htmlFor="adminCategory">Kategori / Alan</label>
                  <select id="adminCategory" value={form.category} onChange={set("category")} className={INPUT}>
                    <option value="etkinlik">🔥 Canlı Sahne & Maç Yayını</option>
                    <option value="mekan">🍸 Mekan & Kafe</option>
                    <option value="tekel">🏪 Tekel & Gece Açık</option>
                    <option value="taksi">🚖 Taksi Durağı</option>
                    <option value="eczane">💊 Nöbetçi Eczane</option>
                    <option value="cicek">💐 Çiçek & Hediye</option>
                  </select>
                </div>
                {form.category === "etkinlik" ? (
                  <div>
                    <div className="flex items-center justify-between mb-1">
                      <label className="block text-slate-400" htmlFor="adminDateTime">Zaman / Tarih &amp; Saat</label>
                      {form.badge && (
                        <span className="text-[10px] text-emerald-400 font-bold">
                          📅 {form.badge}
                        </span>
                      )}
                    </div>
                    <input
                      id="adminDateTime"
                      type="datetime-local"
                      value={rawDateTime}
                      onChange={(e) => {
                        const val = e.target.value;
                        setRawDateTime(val);
                        const formatted = formatTurkishEventDateTime(val);
                        setForm((prev) => ({ ...prev, badge: formatted }));
                      }}
                      className={`${INPUT} [color-scheme:dark] cursor-pointer text-slate-200`}
                    />
                  </div>
                ) : (
                  <div>
                    <label className="block text-slate-400 mb-1" htmlFor="adminBadge">Durum / Rozet</label>
                    <input
                      id="adminBadge"
                      type="text"
                      value={form.badge}
                      onChange={set("badge")}
                      placeholder="Örn: 7/24 Açık veya Paket Servis"
                      className={INPUT}
                    />
                  </div>
                )}
                <div>
                  <div className="flex items-center justify-between mb-1">
                    <label className="block text-slate-400" htmlFor="adminLocation">Mekan / Konum</label>
                    <span className="text-[10px] text-cyan-400 font-bold">🏢 Kayıtlı Mekanlar ({registeredVenues.length})</span>
                  </div>

                  {/* Kayıtlı Mekan Seçim Açılır Menüsü */}
                  <select
                    id="adminVenueSelect"
                    aria-label="Kayıtlı mekan seçimi"
                    defaultValue=""
                    onChange={(e) => {
                      const selectedId = e.target.value;
                      if (!selectedId) return;
                      const v = items.find((it) => it.id === selectedId);
                      if (v) {
                        setForm((prev) => ({
                          ...prev,
                          location: `${v.title} • ${v.location}`,
                          phone: v.phone || prev.phone,
                          wa: v.wa || prev.wa,
                        }));
                      }
                      e.target.value = "";
                    }}
                    className={`${INPUT} mb-1.5 border-cyan-500/50 bg-[#EAF2F5] text-cyan-200 focus:border-cyan-400 cursor-pointer`}
                  >
                    <option value="">👇 Kayıtlı bir mekan seçin (Otomatik Doldurur)...</option>
                    {registeredVenues.length > 0 && (
                      <optgroup label="🍸 Kayıtlı Mekanlar & Kafeler">
                        {registeredVenues.map((v) => (
                          <option key={v.id} value={v.id}>
                            {v.title} ({v.location})
                          </option>
                        ))}
                      </optgroup>
                    )}
                    {otherItems.length > 0 && (
                      <optgroup label="📍 Diğer Kayıtlı İşletmeler">
                        {otherItems.map((v) => (
                          <option key={v.id} value={v.id}>
                            {v.title} ({v.badge || v.category} - {v.location})
                          </option>
                        ))}
                      </optgroup>
                    )}
                  </select>

                  {/* Serbest Düzenleme Metin Kutusu + Datalist */}
                  <input
                    id="adminLocation"
                    list="registered-venues-datalist"
                    type="text"
                    value={form.location}
                    onChange={set("location")}
                    placeholder="Örn: Nihavent Pub • İskele (veya yukarıdaki listeden seçin)"
                    className={INPUT}
                  />
                  <datalist id="registered-venues-datalist">
                    {items.map((v) => (
                      <option key={v.id} value={`${v.title} • ${v.location}`}>
                        {v.title} ({v.category})
                      </option>
                    ))}
                  </datalist>
                </div>
                <div>
                  <label className="block text-slate-400 mb-1" htmlFor="adminPhone">Telefon</label>
                  <input id="adminPhone" type="text" value={form.phone} onChange={set("phone")} placeholder="Örn: 05441234567" className={INPUT} />
                </div>
                <div>
                  <label className="block text-slate-400 mb-1" htmlFor="adminWa">WhatsApp No</label>
                  <input id="adminWa" type="text" value={form.wa} onChange={set("wa")} placeholder="Örn: 905441234567" className={INPUT} />
                </div>
                <div className="sm:col-span-2">
                  <label className="block text-slate-400 mb-1" htmlFor="adminDesc">Açıklama</label>
                  <input id="adminDesc" type="text" value={form.desc} onChange={set("desc")} placeholder="Akış açıklaması..." className={INPUT} />
                </div>
              </div>
              <button
                type="button"
                onClick={save}
                disabled={busy}
                className="w-full py-2.5 bg-rose-600 hover:bg-rose-500 text-[#fff] rounded-xl font-bold transition disabled:opacity-60"
              >
                Kaydet ve Akışta Yayınla
              </button>
            </div>

            <div className="pt-4 border-t border-slate-800 font-mono">
              <h4 className="font-bold text-slate-400 text-xs mb-2">Kayıtlı Canlı Etkinlikler & Mekanlar</h4>
              <div className="space-y-1.5 max-h-52 overflow-y-auto text-xs">
                {sortEventsNewestFirst(events).map((ev) => (
                  <div key={ev.id} className="flex items-center justify-between p-2 rounded-xl bg-rose-500/10 border border-rose-500/20 text-white">
                    <div>
                      <span className="font-bold">{ev.title}</span>
                      <span className="text-rose-400 ml-1">({ev.venue})</span>
                    </div>
                    <button type="button" onClick={() => removeEvent(ev.id)} className="text-rose-400 font-bold px-2 py-0.5 hover:bg-rose-500/20 rounded-sm">
                      Sil
                    </button>
                  </div>
                ))}
                {items.map((item) => (
                  <div key={item.id} className="flex items-center justify-between p-2 rounded-xl bg-slate-950 border border-slate-800">
                    <div>
                      <span className="font-bold text-white">{item.title}</span>
                      <span className="text-slate-400 ml-1">({item.category})</span>
                    </div>
                    <button type="button" onClick={() => removeItem(item.id)} className="text-rose-500 font-bold px-2 py-0.5 hover:bg-rose-500/10 rounded-sm">
                      Sil
                    </button>
                  </div>
                ))}
              </div>
            </div>
          </>
        ) : activeTab === "claims" ? (
          <div className="space-y-5 text-xs">
            {/* Bekleyen Talepler */}
            <div className="space-y-2.5">
              <div className="flex items-center justify-between">
                <h4 className="font-bold text-amber-400 uppercase tracking-wider text-[11px] font-mono">
                  Bekleyen Sahiplik Talepleri ({pendingClaims.length})
                </h4>
              </div>

              {pendingClaims.length === 0 ? (
                <div className="p-4 rounded-2xl bg-slate-950 border border-slate-800 text-slate-500 text-center">
                  Şu an bekleyen onay talebi bulunmuyor.
                </div>
              ) : (
                <div className="space-y-2 max-h-48 overflow-y-auto pr-1">
                  {pendingClaims.map((claim) => (
                    <div
                      key={claim.id}
                      className="p-3 rounded-2xl bg-slate-950 border border-amber-500/30 space-y-2"
                    >
                      <div className="flex items-start justify-between gap-2">
                        <div>
                          <div className="font-bold text-white text-sm">{claim.venueTitle}</div>
                          <div className="flex items-center gap-2 mt-0.5">
                            <Link
                              href={`/u/${claim.userHandle}`}
                              className="font-mono text-cyan-400 hover:underline"
                            >
                              @{claim.userHandle}
                            </Link>
                            <span className="text-slate-500">•</span>
                            <span className="text-slate-400">{claim.phone}</span>
                            {claim.phoneMatchesVenue && (
                              <span className="ml-1.5 rounded bg-amber-500/20 px-1.5 py-0.5 text-[10px] font-bold text-amber-600">
                                ⚠ mekanın numarası
                              </span>
                            )}
                          </div>
                        </div>
                        <div className="flex items-center gap-1.5 shrink-0">
                          <button
                            type="button"
                            onClick={() => handleClaimAction(claim.id, "APPROVED")}
                            className="px-2.5 py-1 rounded-lg bg-emerald-600 hover:bg-emerald-500 text-[#fff] font-bold text-[11px] transition"
                          >
                            ✓ Onayla
                          </button>
                          <button
                            type="button"
                            onClick={() => handleClaimAction(claim.id, "REJECTED")}
                            className="px-2.5 py-1 rounded-lg bg-rose-600 hover:bg-rose-500 text-[#fff] font-bold text-[11px] transition"
                          >
                            ✕ Reddet
                          </button>
                        </div>
                      </div>
                      <p className="text-[11px] text-slate-300 italic bg-[#EAF2F5] p-2 rounded-xl">
                        &ldquo;{claim.note}&rdquo;
                      </p>
                    </div>
                  ))}
                </div>
              )}
            </div>

            {/* Doğrudan Patron Ata */}
            <div className="p-4 rounded-2xl bg-[#F4F8FA] border border-slate-800 space-y-3">
              <h4 className="font-bold text-white text-[11px] uppercase tracking-wider font-mono">
                👑 Doğrudan Mekan Patronu Ata / Yetkilendir
              </h4>
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-2">
                <div>
                  <label className="block text-[10px] text-slate-400 mb-1">Mekan Seç</label>
                  <select
                    value={selectedItemId}
                    onChange={(e) => setSelectedItemId(e.target.value)}
                    className={INPUT}
                  >
                    {items.map((i) => (
                      <option key={i.id} value={i.id}>
                        {i.title} ({i.category})
                      </option>
                    ))}
                  </select>
                </div>
                <div>
                  <label className="block text-[10px] text-slate-400 mb-1">Kullanıcı Rumuzu (Handle)</label>
                  <div className="flex gap-1.5">
                    <input
                      type="text"
                      value={assignHandle}
                      onChange={(e) => setAssignHandle(e.target.value)}
                      placeholder="Örn: burkay"
                      className="flex-1 bg-[#EAF2F5] border border-slate-800 rounded-xl px-2.5 py-2 text-white text-xs font-mono"
                    />
                    <button
                      type="button"
                      onClick={handleAssignOwner}
                      className="px-3 py-2 rounded-xl bg-amber-500 hover:bg-amber-400 text-slate-950 font-bold text-xs shrink-0 transition"
                    >
                      Ata
                    </button>
                  </div>
                </div>
              </div>
            </div>

            {/* Mevcut Mekan Patronları Listesi */}
            <div className="space-y-1.5">
              <h4 className="font-bold text-slate-400 uppercase tracking-wider text-[10px] font-mono">
                Mevcut Mekan Patronları & Temsilcileri
              </h4>
              <div className="space-y-1.5 max-h-44 overflow-y-auto pr-1">
                {items.map((i) => {
                  const prof = getVenueProfile(i);
                  return (
                    <div
                      key={i.id}
                      className="flex items-center justify-between p-2 rounded-xl bg-slate-950 border border-slate-800 text-[11px]"
                    >
                      <div className="flex items-center gap-2 min-w-0">
                        <Link href={`/mekan/${i.id}`} className="font-bold text-white hover:text-amber-300 truncate">
                          {i.title}
                        </Link>
                        {prof.ownerHandle ? (
                          <Link href={`/u/${prof.ownerHandle}`} className="text-amber-400 font-mono font-bold shrink-0">
                            👑 @{prof.ownerHandle}
                          </Link>
                        ) : (
                          <span className="text-slate-600 italic shrink-0">Sahipsiz</span>
                        )}
                      </div>
                      {prof.ownerHandle && (
                        <button
                          type="button"
                          onClick={() => handleRemoveOwner(i.id)}
                          className="text-rose-400 hover:text-rose-300 text-[10px] px-2 py-0.5 rounded bg-slate-900 shrink-0 ml-2"
                        >
                          Yetkiyi Kaldır
                        </button>
                      )}
                    </div>
                  );
                })}
              </div>
            </div>
          </div>
        ) : activeTab === "confessions" ? (
          <div className="space-y-4 text-xs">
            <div className="flex items-center justify-between pb-2 border-b border-slate-800">
              <h4 className="font-bold text-indigo-400 uppercase tracking-wider text-[11px] font-mono">
                Sinop Gece İtirafları Moderasyonu ({adminConfessions.length})
              </h4>
              <button
                type="button"
                onClick={loadConfessions}
                disabled={loadingConfessions}
                className="text-[11px] text-slate-400 hover:text-white px-2 py-1 rounded-lg bg-slate-900 border border-slate-800"
              >
                {loadingConfessions ? "Yenileniyor..." : "↻ Yenile"}
              </button>
            </div>

            {loadingConfessions && adminConfessions.length === 0 ? (
              <div className="p-8 text-center text-slate-400 font-mono text-xs">
                İtiraflar yükleniyor...
              </div>
            ) : adminConfessions.length === 0 ? (
              <div className="p-6 rounded-2xl bg-slate-950 border border-slate-800 text-slate-500 text-center">
                Henüz kayıtlı itiraf bulunmuyor.
              </div>
            ) : (
              <div className="space-y-3 max-h-[55vh] overflow-y-auto pr-1">
                {adminConfessions.map((c) => (
                  <div
                    key={c.id}
                    className={`p-3.5 rounded-2xl border space-y-2 transition ${
                      c.hidden
                        ? "bg-slate-950/60 border-slate-800 opacity-60"
                        : c.reportCount > 0
                        ? "bg-rose-950/20 border-rose-500/40"
                        : "bg-slate-950 border-slate-800"
                    }`}
                  >
                    <div className="flex items-start justify-between gap-2">
                      <div className="flex items-center gap-2">
                        <span className="text-base select-none">{avatarEmoji(c.aliasAvatar)}</span>
                        <div>
                          <div className="flex items-center gap-2 flex-wrap">
                            <span className="font-bold text-white text-xs">{c.aliasName}</span>
                            {c.realAuthorHandle && (
                              <Link
                                href={`/u/${c.realAuthorHandle}`}
                                className="text-[10px] font-mono font-bold text-amber-300 bg-amber-500/20 px-1.5 py-0.2 rounded border border-amber-500/40 hover:underline"
                                title="Admin Görünümü: Gerçek Yazar"
                              >
                                👁️ Gerçek: @{c.realAuthorHandle} {c.realAuthorPhone ? `(${c.realAuthorPhone})` : ""}
                              </Link>
                            )}
                          </div>
                          <div className="flex items-center gap-1.5 text-[10px] text-slate-400 font-mono">
                            <span>#{c.category}</span>
                            {c.venueTitle && <span>• 📍 {c.venueTitle}</span>}
                          </div>
                        </div>
                      </div>

                      <div className="flex items-center gap-1.5 shrink-0">
                        {c.reportCount > 0 && (
                          <span className="px-2 py-0.5 rounded-full bg-rose-500/20 text-rose-300 border border-rose-500/40 font-mono font-bold text-[10px]">
                            🚩 {c.reportCount} Şikayet
                          </span>
                        )}
                        <span
                          className={`px-2 py-0.5 rounded-full text-[10px] font-mono font-bold border ${
                            c.hidden
                              ? "bg-amber-500/10 text-amber-300 border-amber-500/30"
                              : "bg-emerald-500/10 text-emerald-300 border-emerald-500/30"
                          }`}
                        >
                          {c.hidden ? "Gizli" : "Yayında"}
                        </span>
                      </div>
                    </div>

                    <p className="text-xs text-slate-200 bg-[#F4F8FA] p-2.5 rounded-xl border border-slate-900 whitespace-pre-wrap">
                      {c.body}
                    </p>

                    <div className="flex items-center justify-between text-[11px] pt-1">
                      <div className="flex items-center gap-2 text-slate-400 font-mono text-[10px]">
                        <span>🔥 {c.fireCount}</span>
                        <span>😂 {c.laughCount}</span>
                        <span>😱 {c.shockCount}</span>
                        <span>❤️ {c.heartCount}</span>
                        <span>💬 {c.comments?.length || 0}</span>
                      </div>

                      <div className="flex items-center gap-1.5">
                        <button
                          type="button"
                          onClick={() => handleToggleHideConfession(c.id)}
                          className={`px-2.5 py-1 rounded-lg text-[10px] font-bold transition border ${
                            c.hidden
                              ? "bg-emerald-600 hover:bg-emerald-500 text-[#fff] border-emerald-500"
                              : "bg-amber-600 hover:bg-amber-500 text-[#fff] border-amber-500"
                          }`}
                        >
                          {c.hidden ? "Yayına Al" : "Gizle"}
                        </button>
                        <button
                          type="button"
                          onClick={() => handleDeleteConfession(c.id)}
                          className="px-2.5 py-1 rounded-lg bg-rose-600/80 hover:bg-rose-500 text-white text-[10px] font-bold transition"
                        >
                          Sil
                        </button>
                      </div>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </div>
        ) : (
          /* activeTab === "users" - Kullanıcı Rehberi */
          <div className="space-y-4 text-xs font-mono">
            <div className="flex items-center justify-between pb-2 border-b border-slate-800 gap-2 flex-wrap">
              <div>
                <h4 className="font-bold text-cyan-400 uppercase tracking-wider text-[11px] font-mono">
                  Sistemdeki Kayıtlı Kullanıcılar ({adminUsers.length})
                </h4>
                <p className="text-[10px] text-slate-400">Tüm üyelerin gerçek iletişim ve gizlilik verileri</p>
              </div>
              <button
                type="button"
                onClick={loadUsers}
                disabled={loadingUsers}
                className="text-[11px] text-slate-400 hover:text-white px-2 py-1 rounded-lg bg-slate-900 border border-slate-800"
              >
                {loadingUsers ? "Yenileniyor..." : "↻ Yenile"}
              </button>
            </div>

            {/* Arama Kutusu */}
            <div className="relative">
              <input
                type="text"
                value={userSearchQuery}
                onChange={(e) => setUserSearchQuery(e.target.value)}
                placeholder="Rumuz, e-posta veya telefon ile ara..."
                className={INPUT}
              />
            </div>

            {loadingUsers && adminUsers.length === 0 ? (
              <div className="p-8 text-center text-slate-400 font-mono text-xs">
                Kullanıcılar yükleniyor...
              </div>
            ) : (
              <div className="space-y-2.5 max-h-[55vh] overflow-y-auto pr-1">
                {adminUsers
                  .filter((u) => {
                    const q = userSearchQuery.toLowerCase().trim();
                    if (!q) return true;
                    return (
                      u.username.toLowerCase().includes(q) ||
                      (u.email && u.email.toLowerCase().includes(q)) ||
                      (u.phone && u.phone.includes(q))
                    );
                  })
                  .map((u) => (
                    <div
                      key={u.id}
                      className="p-3 rounded-2xl bg-slate-950 border border-slate-800/90 hover:border-slate-700 transition space-y-2"
                    >
                      <div className="flex items-start justify-between gap-2 flex-wrap">
                        <div className="flex items-center gap-2">
                          <span className="text-xl">{avatarEmoji(u.avatar)}</span>
                          <div>
                            <div className="flex items-center gap-2 flex-wrap">
                              <Link
                                href={`/u/${u.username}`}
                                className="font-bold text-white text-xs hover:text-cyan-400 hover:underline"
                              >
                                @{u.username}
                              </Link>
                              {u.role === "ADMIN" ? (
                                <span className="px-1.5 py-0.2 rounded bg-amber-500/20 text-amber-300 border border-amber-500/40 text-[9px] font-bold">
                                  🛡️ ADMIN
                                </span>
                              ) : (
                                <span className="px-1.5 py-0.2 rounded bg-slate-800 text-slate-400 text-[9px]">
                                  USER
                                </span>
                              )}
                              {u.ownedVenues && u.ownedVenues.length > 0 && (
                                <span className="px-1.5 py-0.2 rounded bg-rose-500/20 text-rose-300 border border-rose-500/30 text-[9px] font-bold">
                                  👑 Patron ({u.ownedVenues.join(", ")})
                                </span>
                              )}
                            </div>
                            <div className="text-[11px] text-slate-400">
                              {u.bio || "Biyografi yok"}
                            </div>
                          </div>
                        </div>

                        <div className="text-right text-[10px] text-slate-400">
                          <div>Check-in: <strong className="text-cyan-400">{u.checkinCount}</strong></div>
                          <div>Masa: <strong className="text-amber-400">{u.lobbyCount}</strong> | İtiraf: <strong className="text-rose-400">{u.confessionCount}</strong></div>
                        </div>
                      </div>

                      <div className="grid grid-cols-1 sm:grid-cols-2 gap-2 pt-1 border-t border-slate-900 text-[11px]">
                        <div className="text-slate-300 truncate">
                          📧 {u.email || "E-posta yok"}
                        </div>
                        <div className="flex items-center gap-2">
                          {u.phone ? (
                            <>
                              <a href={`tel:${u.phone}`} className="text-emerald-400 hover:underline">
                                📞 {u.phone}
                              </a>
                              <a
                                href={`https://wa.me/${u.phone.replace(/[^0-9]/g, "")}`}
                                target="_blank"
                                rel="noreferrer"
                                className="text-[10px] px-1.5 py-0.2 rounded bg-emerald-950 text-emerald-300 border border-emerald-500/30 hover:bg-emerald-900"
                              >
                                WA
                              </a>
                            </>
                          ) : (
                            <span className="text-slate-500">Telefon yok</span>
                          )}
                          <span className="text-[10px] text-slate-500 ml-auto font-mono">
                            Mod: {u.checkinVisibility} {u.anonymousMode ? "(Anon)" : ""}
                          </span>
                        </div>
                      </div>
                    </div>
                  ))}
              </div>
            )}
          </div>
        )}
      </div>
    </Modal>
  );
}
