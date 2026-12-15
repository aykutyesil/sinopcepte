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
import { BTN_SECONDARY, ListSkeleton } from "../ui";
import { Icon } from "../icons";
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
      {/* İtiraf yazma kartı: akıştaki yazma kutusuyla aynı açık zemin. */}
      <section className="rounded-2xl border border-[#D6E4EA] bg-[#FFFFFF] p-4 sm:p-5" aria-labelledby="itiraf-baslik">
        <div className="flex items-start justify-between gap-3">
          <div className="min-w-0">
            <div className="flex flex-wrap items-center gap-2">
              <h2 id="itiraf-baslik" className="font-display text-lg font-bold text-[#0B3A4A]">
                Sinop gece itirafları
              </h2>
              <span className="inline-flex items-center gap-1 rounded-full bg-[#E8F0F3] px-2.5 py-0.5 text-xs font-semibold text-[#0B3A4A]">
                <Icon name="shield" className="h-3.5 w-3.5" />
                Anonim
              </span>
            </div>
            <p className="mt-1 text-sm text-[#45636F]">Adın görünmez. Kimseye diyemediğini burada anlat.</p>
          </div>
          <button type="button" onClick={handleOpenCreate} className={`${BTN_SECONDARY} shrink-0 rounded-full`}>
            Ayrıntılı yaz
          </button>
        </div>

        {/* Hızlı itiraf kutusu: yalnız üye girişi yapanlara */}
        {isLoggedIn && (
          <form
            onSubmit={handleQuickSubmit}
            className="mt-4 rounded-xl border border-[#D6E4EA] bg-[#F4F8FA] p-3 transition focus-within:border-[#0B3A4A]"
          >
            <label htmlFor="quick-confession" className="sr-only">
              İtirafını yaz
            </label>
            <textarea
              id="quick-confession"
              rows={2}
              maxLength={500}
              value={quickBody}
              onChange={(e) => setQuickBody(e.target.value)}
              placeholder="Sinop gecesinde ne oldu? Yaz, anonim paylaşılsın."
              className="w-full resize-none bg-transparent text-[15px] text-[#0B3A4A] placeholder-[#86A3AF] focus:outline-hidden"
            />
            {quickError && <p className="mb-1.5 text-xs font-semibold text-[#B02E25]">{quickError}</p>}
            <div className="flex items-center justify-between gap-2">
              <span className={`tabular-nums text-xs ${500 - quickBody.length < 50 ? "text-[#B02E25]" : "text-[#45636F]"}`}>
                {500 - quickBody.length} karakter
              </span>
              <button
                type="submit"
                disabled={quickBusy || !quickBody.trim()}
                className="rounded-full bg-[#0B3A4A] px-4 py-1.5 text-sm font-bold text-[#fff] transition hover:bg-[#0E4A5E] disabled:opacity-40"
              >
                {quickBusy ? "Paylaşılıyor..." : "Paylaş"}
              </button>
            </div>
          </form>
        )}

        <p className="mt-3 text-xs text-[#45636F]">Karadeniz dalgaları sırrını saklar: itiraflarda isim hiçbir yerde gösterilmez.</p>
      </section>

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
                ? "bg-[#0B3A4A] text-[#fff]"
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
                ? "bg-[#0B3A4A] text-[#fff]"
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
            className="px-4 py-2 rounded-2xl bg-[#0B3A4A] hover:bg-[#0E4A5E] text-[#fff] text-xs font-bold transition"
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
