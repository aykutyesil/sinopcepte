"use client";

import { useState } from "react";
import type { MenuItem, VenueProfileData } from "@/lib/venue-profile";
import { saveVenueProfile } from "@/lib/venue-profile";

import { Modal } from "@/components/Modal";
import { uploadImage } from "@/lib/images";
import { formatPrice } from "@/lib/price";
export function EditVenueModal({
  profile,
  isOpen,
  onClose,
  onSaved,
}: {
  profile: VenueProfileData;
  isOpen: boolean;
  onClose: () => void;
  onSaved: () => void;
}) {
  const [title, setTitle] = useState(profile.title);
  const [location, setLocation] = useState(profile.location);
  const [phone, setPhone] = useState(profile.phone);
  const [wa, setWa] = useState(profile.wa);
  const [mapUrl, setMapUrl] = useState(profile.mapUrl);
  const [desc, setDesc] = useState(profile.desc);
  const [badge, setBadge] = useState(profile.badge);
  const [photos, setPhotos] = useState<string[]>(profile.photos || []);
  const [newPhotoUrl, setNewPhotoUrl] = useState("");

  const [menu, setMenu] = useState<MenuItem[]>(profile.menu || []);
  const [newMenuCat, setNewMenuCat] = useState("Öne Çıkanlar");
  const [newMenuName, setNewMenuName] = useState("");
  const [newMenuPrice, setNewMenuPrice] = useState("");
  const [newMenuDesc, setNewMenuDesc] = useState("");
  const [newMenuImage, setNewMenuImage] = useState<string | null>(null);
  /** Düzenlenen ürünün id'si; null ise form yeni ürün ekler. */
  const [editingId, setEditingId] = useState<string | null>(null);

  const startEdit = (m: MenuItem) => {
    setEditingId(m.id);
    setNewMenuName(m.name);
    setNewMenuPrice(m.price.replace(/₺|\bTL\b/gi, "").trim());
    setNewMenuCat(m.category);
    setNewMenuDesc(m.desc ?? "");
    setNewMenuImage(m.image ?? null);
    setImageError(null);
  };

  const resetForm = () => {
    setEditingId(null);
    setNewMenuName("");
    setNewMenuPrice("");
    setNewMenuDesc("");
    setNewMenuImage(null);
  };
  const [imageBusy, setImageBusy] = useState<string | null>(null);
  const [imageError, setImageError] = useState<string | null>(null);

  /** target: "new" yeni ürün, yoksa var olan ürünün id'si. */
  const pickImage = async (file: File | undefined, target: string) => {
    if (!file) return;
    setImageBusy(target);
    setImageError(null);
    try {
      const url = await uploadImage(file);
      if (target === "new") setNewMenuImage(url);
      else setMenu((prev) => prev.map((m) => (m.id === target ? { ...m, image: url } : m)));
    } catch (e) {
      setImageError(e instanceof Error ? e.message : "Görsel yüklenemedi.");
    } finally {
      setImageBusy(null);
    }
  };

  const [activeTab, setActiveTab] = useState<"info" | "photos" | "menu">("info");

  if (!isOpen) return null;

  const handleAddPhoto = () => {
    const url = newPhotoUrl.trim();
    if (url) {
      setPhotos([...photos, url]);
      setNewPhotoUrl("");
    }
  };

  const handleRemovePhoto = (idx: number) => {
    setPhotos(photos.filter((_, i) => i !== idx));
  };

  const handleAddMenuItem = () => {
    if (!newMenuName.trim() || !newMenuPrice.trim()) return;
    const item: MenuItem = {
      id: editingId ?? "menu-" + Date.now(),
      category: newMenuCat.trim() || "Diğer",
      name: newMenuName.trim(),
      price: newMenuPrice.trim(),
      desc: newMenuDesc.trim() || undefined,
      image: newMenuImage ?? undefined,
    };
    // Düzenlemede ürün listedeki yerinde kalır.
    setMenu(editingId ? menu.map((m) => (m.id === editingId ? item : m)) : [...menu, item]);
    resetForm();
  };

  const handleRemoveMenuItem = (id: string) => {
    if (id === editingId) resetForm();
    setMenu(menu.filter((m) => m.id !== id));
  };

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    saveVenueProfile({
      itemId: profile.itemId,
      title: title.trim() || profile.title,
      location: location.trim() || profile.location,
      phone: phone.trim(),
      wa: wa.trim(),
      mapUrl: mapUrl.trim(),
      desc: desc.trim(),
      badge: badge.trim() || profile.badge,
      photos,
      menu,
    });
    onSaved();
    onClose();
  };

  return (
    <Modal onClose={onClose} className="fixed inset-0 z-50 flex items-center justify-center p-3 sm:p-4 bg-black/80 backdrop-blur-md overflow-y-auto animate-fade-in">
      <div className="relative w-full max-w-xl bg-[#EAF2F5] border border-amber-500/40 rounded-3xl p-5 sm:p-6  text-slate-100 max-h-[92vh] overflow-y-auto">
        <div className="flex items-center justify-between pb-3 mb-4 border-b border-slate-800">
          <div className="flex items-center gap-2.5">
            <div>
              <h3 className="text-base sm:text-lg font-black text-white font-display">
                Mekan Profilini Düzenle
              </h3>
              <p className="text-xs text-amber-200 tabular-nums">
                {profile.title} • Patron Yetkisi
              </p>
            </div>
          </div>
          <button
            onClick={onClose}
            className="w-8 h-8 rounded-full bg-slate-800 hover:bg-slate-700 text-slate-300 flex items-center justify-center text-sm transition"
          >
            ✕
          </button>
        </div>

        {/* Tab Butonları */}
        <div className="flex gap-1.5 p-1 bg-slate-900/80 rounded-2xl border border-slate-800 mb-4">
          <button
            type="button"
            onClick={() => setActiveTab("info")}
            className={`flex-1 py-1.5 px-3 rounded-xl text-xs font-bold transition ${
              activeTab === "info" ? "bg-amber-500 text-slate-50 " : "text-slate-400 hover:text-white"
            }`}
          >
             Temel Bilgiler
          </button>
          <button
            type="button"
            onClick={() => setActiveTab("photos")}
            className={`flex-1 py-1.5 px-3 rounded-xl text-xs font-bold transition ${
              activeTab === "photos" ? "bg-amber-500 text-slate-50 " : "text-slate-400 hover:text-white"
            }`}
          >
             Fotoğraflar ({photos.length})
          </button>
          <button
            type="button"
            onClick={() => setActiveTab("menu")}
            className={`flex-1 py-1.5 px-3 rounded-xl text-xs font-bold transition ${
              activeTab === "menu" ? "bg-amber-500 text-slate-50 " : "text-slate-400 hover:text-white"
            }`}
          >
             Menü ({menu.length})
          </button>
        </div>

        <form onSubmit={handleSubmit} className="space-y-4 text-xs">
          {activeTab === "info"&& (
            <div className="space-y-3">
              <div>
                <label className="block text-xs font-bold text-slate-300 mb-1">Mekan Başlığı</label>
                <input
                  type="text"
                  value={title}
                  onChange={(e) => setTitle(e.target.value)}
                  className="w-full p-2.5 rounded-xl bg-[#F4F8FA] border border-slate-800 text-white focus:border-amber-500 focus:outline-hidden"
                  required
                />
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-2 gap-2.5">
                <div>
                  <label className="block text-xs font-bold text-slate-300 mb-1">Kategori / Rozet</label>
                  <input
                    type="text"
                    value={badge}
                    onChange={(e) => setBadge(e.target.value)}
                    className="w-full p-2.5 rounded-xl bg-[#F4F8FA] border border-slate-800 text-white focus:border-amber-500 focus:outline-hidden"
                  />
                </div>
                <div>
                  <label className="block text-xs font-bold text-slate-300 mb-1">Açık Adres / Konum</label>
                  <input
                    type="text"
                    value={location}
                    onChange={(e) => setLocation(e.target.value)}
                    placeholder="Örn: İskele Caddesi No:12"
                    className="w-full p-2.5 rounded-xl bg-[#F4F8FA] border border-slate-800 text-white focus:border-amber-500 focus:outline-hidden"
                    required
                  />
                </div>
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-2 gap-2.5">
                <div>
                  <label className="block text-xs font-bold text-slate-300 mb-1">Telefon Numarası</label>
                  <input
                    type="text"
                    value={phone}
                    onChange={(e) => setPhone(e.target.value)}
                    placeholder="05xx xxx xx xx"
                    className="w-full p-2.5 rounded-xl bg-[#F4F8FA] border border-slate-800 text-white focus:border-amber-500 focus:outline-hidden"
                  />
                </div>
                <div>
                  <label className="block text-xs font-bold text-slate-300 mb-1">WhatsApp Sipariş / Rezerve</label>
                  <input
                    type="text"
                    value={wa}
                    onChange={(e) => setWa(e.target.value)}
                    placeholder="905xxxxxxxxx"
                    className="w-full p-2.5 rounded-xl bg-[#F4F8FA] border border-slate-800 text-white focus:border-amber-500 focus:outline-hidden"
                  />
                </div>
              </div>

              <div>
                <label className="block text-xs font-bold text-slate-300 mb-1">Google Maps / Harita Linki</label>
                <input
                  type="text"
                  value={mapUrl}
                  onChange={(e) => setMapUrl(e.target.value)}
                  placeholder="https://maps.google.com/?q=..."
                  className="w-full p-2.5 rounded-xl bg-[#F4F8FA] border border-slate-800 text-white focus:border-amber-500 focus:outline-hidden"
                />
              </div>

              <div>
                <label className="block text-xs font-bold text-slate-300 mb-1">Mekan Açıklaması & Konsepti</label>
                <textarea
                  value={desc}
                  onChange={(e) => setDesc(e.target.value)}
                  rows={3}
                  className="w-full p-2.5 rounded-xl bg-[#F4F8FA] border border-slate-800 text-white focus:border-amber-500 focus:outline-hidden"
                />
              </div>
            </div>
          )}

          {activeTab === "photos"&& (
            <div className="space-y-3">
              <div className="flex gap-2">
                <input
                  type="url"
                  value={newPhotoUrl}
                  onChange={(e) => setNewPhotoUrl(e.target.value)}
                  placeholder="Fotoğraf URL'si ekle (https://...)"
                  className="flex-1 p-2.5 rounded-xl bg-[#F4F8FA] border border-slate-800 text-white focus:border-amber-500 focus:outline-hidden text-xs"
                />
                <button
                  type="button"
                  onClick={handleAddPhoto}
                  className="px-4 py-2.5 rounded-xl font-bold transition bg-[#0B3A4A] hover:bg-[#0E4A5E] text-[#fff]"
                >
                  + Ekle
                </button>
              </div>

              <div className="grid grid-cols-2 sm:grid-cols-3 gap-2.5 max-h-64 overflow-y-auto pr-1">
                {photos.map((url, i) => (
                  <div key={i} className="relative rounded-xl overflow-hidden border border-slate-800 group h-28 bg-slate-900">
                    {/* eslint-disable-next-line @next/next/no-img-element */}
                    <img src={url} alt={`Mekan fotoğrafı ${i + 1}`} className="w-full h-full object-cover" />
                    <button
                      type="button"
                      onClick={() => handleRemovePhoto(i)}
                      className="absolute top-1.5 right-1.5 w-6 h-6 rounded-full bg-rose-600/90 text-white text-xs flex items-center justify-center opacity-80 hover:opacity-100 transition "
                    >
                      ✕
                    </button>
                  </div>
                ))}
              </div>
            </div>
          )}

          {activeTab === "menu" && (
            <div className="space-y-3">
              <div className={`space-y-2 rounded-2xl border p-3 ${editingId ? "border-[#0B3A4A] bg-[#E8F0F3]" : "border-[#D6E4EA] bg-[#F4F8FA]"}`}>
                {editingId && <p className="text-xs font-semibold text-[#0B3A4A]">Ürünü düzenliyorsun</p>}
                <div className="flex gap-3">
                  <ImagePicker
                    id="menu-new-image"
                    url={newMenuImage}
                    busy={imageBusy === "new"}
                    onPick={(f) => pickImage(f, "new")}
                    onClear={() => setNewMenuImage(null)}
                  />
                  <div className="grid flex-1 grid-cols-2 gap-2">
                    <input
                      type="text"
                      value={newMenuName}
                      onChange={(e) => setNewMenuName(e.target.value)}
                      placeholder="Ürün adı"
                      aria-label="Ürün adı"
                      className={`${FIELD} col-span-2`}
                    />
                    <div className="relative">
                      <input
                        type="text"
                        inputMode="decimal"
                        value={newMenuPrice}
                        onChange={(e) => setNewMenuPrice(e.target.value.replace(/[^\d.,]/g, ""))}
                        placeholder="Fiyat"
                        aria-label="Fiyat (TL)"
                        className={`${FIELD} w-full pr-8`}
                      />
                      <span className="pointer-events-none absolute right-3 top-1/2 -translate-y-1/2 text-sm font-semibold text-[#45636F]" aria-hidden="true">
                        ₺
                      </span>
                    </div>
                    <input
                      type="text"
                      value={newMenuCat}
                      onChange={(e) => setNewMenuCat(e.target.value)}
                      placeholder="Kategori"
                      aria-label="Kategori"
                      className={FIELD}
                    />
                  </div>
                </div>
                <div className="flex gap-2">
                  <input
                    type="text"
                    value={newMenuDesc}
                    onChange={(e) => setNewMenuDesc(e.target.value)}
                    placeholder="Açıklama (isteğe bağlı)"
                    aria-label="Açıklama"
                    className={`${FIELD} flex-1`}
                  />
                  <button
                    type="button"
                    onClick={handleAddMenuItem}
                    disabled={!newMenuName.trim() || !newMenuPrice.trim() || imageBusy === "new"}
                    className="shrink-0 rounded-full bg-[#0B3A4A] px-4 py-2 text-sm font-bold text-[#fff] transition hover:bg-[#0E4A5E] disabled:opacity-40"
                  >
                    {editingId ? "Değişikliği kaydet" : "Ürünü ekle"}
                  </button>
                  {editingId && (
                    <button
                      type="button"
                      onClick={resetForm}
                      className="shrink-0 rounded-full border border-[#D6E4EA] bg-[#FFFFFF] px-4 py-2 text-sm font-semibold text-[#0B3A4A] hover:bg-[#F4F8FA]"
                    >
                      Vazgeç
                    </button>
                  )}
                </div>
                {imageError && (
                  <p role="alert" className="text-xs font-semibold text-[#B02E25]">
                    {imageError}
                  </p>
                )}
              </div>

              <ul className="max-h-72 space-y-1.5 overflow-y-auto pr-1">
                {menu.map((m) => (
                  <li
                    key={m.id}
                    className={`flex items-center gap-3 rounded-xl border bg-[#FFFFFF] p-2.5 ${m.id === editingId ? "border-[#0B3A4A]" : "border-[#D6E4EA]"}`}
                  >
                    <ImagePicker
                      id={`menu-img-${m.id}`}
                      small
                      url={m.image ?? null}
                      busy={imageBusy === m.id}
                      onPick={(f) => pickImage(f, m.id)}
                      onClear={() => setMenu((prev) => prev.map((x) => (x.id === m.id ? { ...x, image: undefined } : x)))}
                    />
                    <div className="min-w-0 flex-1">
                      <div className="flex items-center gap-2">
                        <span className="truncate text-sm font-semibold text-[#0B3A4A]">{m.name}</span>
                        <span className="shrink-0 text-sm font-bold tabular-nums text-[#0B3A4A]">{formatPrice(m.price)}</span>
                      </div>
                      <p className="truncate text-xs text-[#45636F]">
                        {m.category}
                        {m.desc ? ` · ${m.desc}` : ""}
                      </p>
                    </div>
                    <button
                      type="button"
                      onClick={() => startEdit(m)}
                      className="shrink-0 rounded-full px-2.5 py-1 text-xs font-semibold text-[#0B3A4A] hover:bg-[#E8F0F3]"
                      aria-label={`${m.name} ürününü düzenle`}
                    >
                      Düzenle
                    </button>
                    <button
                      type="button"
                      onClick={() => handleRemoveMenuItem(m.id)}
                      className="shrink-0 rounded-full px-2.5 py-1 text-xs font-semibold text-[#B02E25] hover:bg-[#B02E25]/10"
                      aria-label={`${m.name} ürününü sil`}
                    >
                      Sil
                    </button>
                  </li>
                ))}
              </ul>
            </div>
          )}

          <div className="pt-2 flex items-center gap-2 border-t border-slate-800">
            <button
              type="button"
              onClick={onClose}
              className="flex-1 py-3 px-4 rounded-xl bg-slate-800 hover:bg-slate-700 text-slate-300 font-bold transition"
            >
              Vazgeç
            </button>
            <button
              type="submit"
              className="flex-2 py-3 px-4 rounded-xl bg-[#0B3A4A] hover:opacity-95 text-[#fff] font-black   transition"
            >
               Değişiklikleri Kaydet
            </button>
          </div>
        </form>
      </div>
    </Modal>
  );
}

const FIELD =
  "rounded-xl border border-[#D6E4EA] bg-[#FFFFFF] px-3 py-2 text-sm text-[#0B3A4A] focus:border-[#0B3A4A] focus:outline-hidden";

/** Ürün görseli seçici: kare önizleme; tıklayınca dosya seçilir, × ile kaldırılır. */
function ImagePicker({
  id,
  url,
  busy,
  small = false,
  onPick,
  onClear,
}: {
  id: string;
  url: string | null;
  busy: boolean;
  small?: boolean;
  onPick: (f: File | undefined) => void;
  onClear: () => void;
}) {
  const size = small ? "h-12 w-12" : "h-[88px] w-[88px]";
  return (
    <div className={`relative shrink-0 ${size}`}>
      <label
        htmlFor={id}
        className={`flex h-full w-full cursor-pointer items-center justify-center overflow-hidden rounded-xl border border-dashed border-[#B2C8D1] bg-[#FFFFFF] text-[#45636F] transition hover:border-[#0B3A4A] hover:text-[#0B3A4A] ${busy ? "animate-pulse" : ""}`}
        title={url ? "Görseli değiştir" : "Görsel ekle"}
      >
        {url ? (
          // eslint-disable-next-line @next/next/no-img-element
          <img src={url} alt="" className="h-full w-full object-cover" />
        ) : (
          <span className="flex flex-col items-center gap-0.5 text-[11px] font-semibold">
            <svg viewBox="0 0 24 24" className={small ? "h-5 w-5" : "h-6 w-6"} fill="none" stroke="currentColor" strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
              <path d="M4 6h16v12H4zM8 13l3-3 5 5M14 12l2-2 4 4M9 9.5h.01" />
            </svg>
            {!small && (busy ? "Yükleniyor" : "Görsel ekle")}
          </span>
        )}
        <span className="sr-only">{url ? "Ürün görselini değiştir" : "Ürün görseli ekle"}</span>
      </label>
      <input
        id={id}
        type="file"
        accept="image/jpeg,image/png,image/webp"
        className="sr-only"
        disabled={busy}
        onChange={(e) => {
          onPick(e.target.files?.[0]);
          e.target.value = "";
        }}
      />
      {url && !busy && (
        <button
          type="button"
          onClick={onClear}
          aria-label="Görseli kaldır"
          className="absolute -right-1.5 -top-1.5 flex h-5 w-5 items-center justify-center rounded-full border border-[#D6E4EA] bg-[#FFFFFF] text-xs text-[#0B3A4A] hover:bg-[#F4F8FA]"
        >
          ✕
        </button>
      )}
    </div>
  );
}
