"use client";

import { useEffect, useState, useCallback } from "react";
import { useRouter } from "next/navigation";
import type { AuthUser } from "@/lib/types";
import {
  CONFESSION_CATEGORIES,
  CONFESSIONS_UPDATED_EVENT,
  createConfession,
  fetchConfessionsFromBackend,
  getConfessions,
  type Confession,
  type ConfessionCategory,
} from "@/lib/confessions";
import { ConfessionCard } from "./ConfessionCard";
import { CreateConfessionModal } from "./CreateConfessionModal";
import { PostsFeed, type FeedMode } from "./PostsFeed";
import { UnderlineTabs } from "../UnderlineTabs";
import { ListSkeleton } from "../ui";
import { matchesQuery } from "@/lib/trends";
import { TagClickContext } from "../RichText";

function ConfessionsList({
  me,
  query = "",
}: {
  me?: AuthUser | null;
  query?: string;
}) {
  const router = useRouter();
  const [confessions, setConfessions] = useState<Confession[]>([]);
  const [sort, setSort] = useState<"new" | "hot">("new");
  const [activeCategory, setActiveCategory] = useState<
    ConfessionCategory | "all"
  >("all");
  const [createModalOpen, setCreateModalOpen] = useState(false);
  const [loading, setLoading] = useState(false);
  const [quickBody, setQuickBody] = useState("");
  const [quickBusy, setQuickBusy] = useState(false);
  const [quickError, setQuickError] = useState<string | null>(null);

  const isLoggedIn = Boolean(me && (me.handle || me.username));

  const loadData = useCallback(async () => {
    setLoading(true);
    try {
      const data = await fetchConfessionsFromBackend(
        sort,
        activeCategory === "all" ? undefined : activeCategory,
      );
      setConfessions(data);
    } catch {
      setConfessions(getConfessions());
    } finally {
      setLoading(false);
    }
  }, [sort, activeCategory]);

  useEffect(() => {
    const timer = setTimeout(() => {
      loadData();
    }, 0);
    const onUpdated = () => loadData();
    window.addEventListener(CONFESSIONS_UPDATED_EVENT, onUpdated);
    return () => {
      clearTimeout(timer);
      window.removeEventListener(CONFESSIONS_UPDATED_EVENT, onUpdated);
    };
  }, [loadData]);

  const handleOpenCreate = () => {
    if (!isLoggedIn) {
      router.push("/giris");
      return;
    }
    setCreateModalOpen(true);
  };

  const handleQuickSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    const trimmed = quickBody.trim();
    if (!trimmed) return;
    setQuickBusy(true);
    setQuickError(null);
    try {
      const created = await createConfession({
        body: trimmed,
        category: "gece",
        customAliasTheme: "marti",
      });
      handleConfessionCreated(created);
      setQuickBody("");
    } catch (err: unknown) {
      setQuickError(
        err instanceof Error && err.message === "UNAUTHORIZED"
          ? "İtiraf paylaşmak için giriş yapmalısın."
          : err instanceof Error
            ? err.message
            : "İtiraf paylaşılamadı.",
      );
    } finally {
      setQuickBusy(false);
    }
  };

  const handleConfessionCreated = (newConfession: Confession) => {
    setConfessions((prev) => [
      newConfession,
      ...prev.filter((c) => c.id !== newConfession.id),
    ]);
  };

  const handleConfessionDeleted = (id: string) => {
    setConfessions((prev) => prev.filter((c) => c.id !== id));
  };

  const handleConfessionUpdated = (updated: Confession) => {
    setConfessions((prev) =>
      prev.map((c) => (c.id === updated.id ? updated : c)),
    );
  };

  return (
    <div className="space-y-4">
      {/* Üst Banner & CTA */}
      <div className="rounded-3xl p-4 sm:p-6 bg-[#0B3A4A] border border-indigo-500/40  relative overflow-hidden">
        <div className="relative z-10">
          <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3 mb-3">
            <div className="flex items-center gap-2.5">
              <div className="w-11 h-11 rounded-2xl bg-indigo-500/20 border border-indigo-500/50 flex items-center justify-center text-2xl  shrink-0"></div>
              <div>
                <div className="flex items-center gap-2">
                  <h2 className="text-base sm:text-xl font-black text-white font-display">
                    Sinop Gece İtirafları
                  </h2>
                  <span className="text-xs tabular-nums font-bold px-2 py-0.5 rounded-full bg-rose-500 text-[#fff] animate-pulse">
                    %100 ANONİM
                  </span>
                </div>
                <p className="text-xs text-slate-300 mt-0.5">
                  Kimliğini gizle, Sinop gecesinde olup bitenleri veya kimseye
                  diyemediklerini anlat!
                </p>
              </div>
            </div>

            <button
              type="button"
              onClick={handleOpenCreate}
              className="px-4 py-2 rounded-2xl bg-[#0B3A4A] hover:from-rose-500 hover:to-indigo-500 text-[#fff] font-bold text-xs sm:text-sm transition  flex items-center justify-center gap-1.5 shrink-0 active:scale-95"
            >
              <span>+ İtiraf Yaz</span>
            </button>
          </div>

          {/* Hızlı itiraf kutusu: yalnız üye girişi yapanlara */}
          {isLoggedIn && (
            <form
              onSubmit={handleQuickSubmit}
              className="mb-3 rounded-2xl bg-[#F4F8FA]/80 border border-indigo-500/30 focus-within:border-indigo-400 p-2.5 transition"
            >
              <textarea
                rows={2}
                maxLength={500}
                value={quickBody}
                onChange={(e) => setQuickBody(e.target.value)}
                placeholder="Sinop gecesinde ne oldu? İtirafını buraya yaz, rumuzunla anonim paylaşılır..."
                className="w-full bg-transparent text-sm text-white placeholder-slate-500 focus:outline-hidden resize-none"
              />
              {quickError && (
                <p className="text-xs text-rose-400 font-bold mb-1.5">
                  {quickError}
                </p>
              )}
              <div className="flex items-center justify-between gap-2">
                <span
                  className={`tabular-nums text-xs ${500 - quickBody.length < 50 ? "text-rose-400" : "text-slate-500"}`}
                >
                  {500 - quickBody.length} karakter
                </span>
                <button
                  type="submit"
                  disabled={quickBusy || !quickBody.trim()}
                  className="px-4 py-1.5 rounded-xl bg-[#0B3A4A] hover:from-rose-500 hover:to-indigo-500 disabled:opacity-50 text-[#fff] font-bold text-xs transition active:scale-95"
                >
                  {quickBusy ? "Paylaşılıyor..." : "Paylaş "}
                </button>
              </div>
            </form>
          )}

          {/* İstatistik & Bilgi Çubuğu */}
          <div className="pt-2 border-t border-indigo-500/20 flex flex-wrap items-center justify-between gap-2 text-xs text-indigo-200/80 tabular-nums">
            <span> Karadeniz dalgaları sırrını saklar</span>
            <span> Sıfır isim sızıntısı garantisi</span>
          </div>
        </div>
      </div>

      {/* Filtre ve Sıralama Çubuğu */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-2.5 pt-1">
        {/* Kategori Hapları */}
        <div className="flex items-center gap-1.5 overflow-x-auto pb-1 sm:pb-0 scrollbar-none">
          <button
            type="button"
            onClick={() => setActiveCategory("all")}
            className={`px-3 py-1.5 rounded-xl text-xs font-bold transition whitespace-nowrap border ${
              activeCategory === "all"
                ? "text-[#fff] bg-[#0B3A4A] text-[#fff] border border-[#0B3A4A] font-semibold"
                : "bg-[#FFFFFF] text-[#45636F] border border-[#D6E4EA] hover:text-[#0B3A4A] hover:border-[#0B3A4A]/40"
            }`}
          >
            Tümü ({confessions.length})
          </button>
          {(Object.keys(CONFESSION_CATEGORIES) as ConfessionCategory[]).map(
            (catKey) => {
              const info = CONFESSION_CATEGORIES[catKey];
              const isSel = activeCategory === catKey;
              return (
                <button
                  key={catKey}
                  type="button"
                  onClick={() => setActiveCategory(catKey)}
                  className={`px-3 py-1.5 rounded-xl text-xs font-bold transition whitespace-nowrap border flex items-center gap-1 ${
                    isSel
                      ? `${info.badgeClass} ring-1 ring-white/30`
                      : "bg-slate-900/90 text-slate-400 hover:text-white border-slate-800"
                  }`}
                >
                  <span>{info.label}</span>
                </button>
              );
            },
          )}
        </div>

        {/* Sıralama Toggles (En Yeniler / Trendler) */}
        <div className="flex items-center gap-1 bg-slate-900/90 p-1 rounded-2xl border border-slate-800 shrink-0 self-start sm:self-auto">
          <button
            type="button"
            onClick={() => setSort("new")}
            className={`px-2.5 py-1 rounded-xl text-xs font-bold transition ${
              sort === "new"
                ? "bg-indigo-600 text-[#fff]"
                : "text-slate-400 hover:text-white"
            }`}
          >
            En Yeniler
          </button>
          <button
            type="button"
            onClick={() => setSort("hot")}
            className={`px-2.5 py-1 rounded-xl text-xs font-bold transition ${
              sort === "hot"
                ? "bg-amber-600 text-white"
                : "text-slate-400 hover:text-white"
            }`}
          >
            Trendler
          </button>
        </div>
      </div>

      {/* İtiraf Akışı */}
      {loading && confessions.length === 0 ? (
        <ListSkeleton />
      ) : confessions.length === 0 ? (
        <div className="p-10 rounded-3xl bg-[#F4F8FA] border border-slate-800 text-center space-y-3">
          <div className="text-4xl"></div>
          <h3 className="text-white font-bold text-base">
            Bu kategoride henüz itiraf yok
          </h3>
          <p className="text-xs text-slate-400 max-w-sm mx-auto">
            İlk itirafı sen yaz, Sinop gecesi hareketlensin!
          </p>
          <button
            type="button"
            onClick={handleOpenCreate}
            className="px-4 py-2 rounded-2xl bg-indigo-600 hover:bg-indigo-500 text-[#fff] text-xs font-bold transition"
          >
            + İlk İtirafı Sen Yaz
          </button>
        </div>
      ) : (
        <div className="space-y-3">
          {confessions
            .filter((c) => matchesQuery(c.body, query))
            .map((confession) => (
              <ConfessionCard
                key={confession.id}
                confession={confession}
                me={me}
                onDeleted={() => handleConfessionDeleted(confession.id)}
                onUpdated={handleConfessionUpdated}
              />
            ))}
        </div>
      )}

      {/* İtiraf Ekle Modalı */}
      <CreateConfessionModal
        isOpen={createModalOpen}
        onClose={() => setCreateModalOpen(false)}
        onSuccess={handleConfessionCreated}
      />
    </div>
  );
}

/** İki sekme: "Feed"(isimli, Twitter tarzı gönderiler) ve "İtiraflar"(anonim). */
export function ConfessionFeed({
  me,
  query = "",
  onQuery,
}: {
  me?: AuthUser | null;
  query?: string;
  onQuery?: (q: string) => void;
}) {
  const [tab, setTab] = useState<"feed" | "itiraf">("feed");
  const [mode, setMode] = useState<FeedMode>("foryou");
  return (
    // Twitter düzeni: sütun kenardan kenara, sekmeler alt çizgili, gönderiler çizgiyle ayrılır.
    <TagClickContext.Provider value={onQuery ?? null}>
      <div className="-mx-2.5 -mt-4 xs:-mx-3 sm:-mx-6">
        <UnderlineTabs
          label="Akış türü"
          value={tab}
          onChange={setTab}
          tabs={[
            { key: "feed", label: "Akış" },
            { key: "itiraf", label: "İtiraflar" },
          ]}
        />
        {tab === "feed" ? (
          <>
            <UnderlineTabs
              label="Akışta ne gösterilsin"
              value={mode}
              onChange={setMode}
              tabs={[
                { key: "foryou", label: "Sana özel" },
                { key: "following", label: "Takip ediliyor" },
              ]}
            />
            <PostsFeed me={me} query={query} mode={mode} />
          </>
        ) : (
          <div className="px-2.5 pt-4 xs:px-3 sm:px-6">
            <ConfessionsList me={me} query={query} />
          </div>
        )}
      </div>
    </TagClickContext.Provider>
  );
}
