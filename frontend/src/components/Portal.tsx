"use client";

import { useEffect, useMemo, useState } from "react";
import { usePathname, useRouter } from "next/navigation";
import { buildFeed } from "@/lib/feed";
import { fetchMe, isAdmin as hasAdminRole, logout } from "@/lib/client-api";
import type { AuthUser, FeedFilter, LiveEvent, PortalData } from "@/lib/types";
import { useWeather } from "@/hooks/useWeather";
import { useFeatures } from "@/hooks/useFeatures";
import { TAB_FEATURE, isOn } from "@/lib/features";
import { TAB_DEFAULT_FILTER, TAB_META, TAB_PATHS, tabForFilter, tabForPath } from "@/lib/tabs";
import { Dock } from "./Dock";
import { MobileBrand } from "./MobileBrand";
import { FeedHeader, type MainTab } from "./FeedHeader";
import { FeedStream } from "./FeedStream";
import { RightRail } from "./rail/RightRail";
import { AdminFloatingBar } from "./admin/AdminFloatingBar";
import { AdminLoginModal } from "./admin/AdminLoginModal";
import { AdminPanelModal } from "./admin/AdminPanelModal";
import { Okeye4Feed } from "./okeye4/Okeye4Feed";
import { ConfessionFeed } from "./confession/ConfessionFeed";
import { VenueFeed } from "./venue/VenueFeed";
import { MarketplaceFeed } from "./marketplace/MarketplaceFeed";
import { CampusNotesFeed } from "./campus/CampusNotesFeed";
import { DolmusFeed } from "./dolmus/DolmusFeed";
import { JobsFeed } from "./jobs/JobsFeed";
import { SharedTaxiFeed } from "./taxi/SharedTaxiFeed";
import { LoginWall } from "./guest/LoginWall";
import { NotificationsModal } from "./notifications/NotificationsModal";
import { getVenueEvents, toLiveEvent, VENUE_UPDATED_EVENT } from "@/lib/venue-profile";

// Legacy portal.html SPA düzeni: sol dock (20-30), orta akış (32-230), sağ ray (231-314).
// SSR'dan `data` dolu gelir (yükleniyor durumu yok); yalnız istemci yenilemelerinde `null` olabilir.

export function Portal({ data }: { data: PortalData | null }) {
  const router = useRouter();
  const weather = useWeather();
  const features = useFeatures();

  // Açık sekme adresten gelir (/taksi, /dolmus...): link paylaşılır, geri tuşu ve yenileme çalışır.
  const activeTab = tabForPath(usePathname());
  const [picked, setPicked] = useState<{ tab: MainTab; filter: FeedFilter }>({ tab: "mekan", filter: "mekan" });
  // Dock filtresi o sekmede seçildiyse geçerli; sekme (adres) değişince sekmenin varsayılanına döner.
  const effectiveFilter: FeedFilter = picked.tab === activeTab ? picked.filter : TAB_DEFAULT_FILTER[activeTab];
  const [query, setQuery] = useState("");
  const [me, setMe] = useState<AuthUser | null | undefined>(undefined);
  const [loginOpen, setLoginOpen] = useState(false);
  const [panelOpen, setPanelOpen] = useState(false);
  const [notifOpen, setNotifOpen] = useState(false);

  const [customEvents, setCustomEvents] = useState<LiveEvent[]>([]);

  useEffect(() => {
    const timer = setTimeout(() => {
      setCustomEvents(getVenueEvents().map(toLiveEvent));
    }, 0);
    const onUpdate = () => setCustomEvents(getVenueEvents().map(toLiveEvent));
    window.addEventListener(VENUE_UPDATED_EVENT, onUpdate);
    return () => {
      clearTimeout(timer);
      window.removeEventListener(VENUE_UPDATED_EVENT, onUpdate);
    };
  }, []);

  const loading = data === null;
  // Props'tan türet (state'e kopyalama yok) → router.refresh() sonrası akış güncellenir.
  const items = useMemo(() => data?.items ?? [], [data]);
  const events = useMemo(() => [...customEvents, ...(data?.events ?? [])], [customEvents, data]);
  const backendError = !loading && (data.items === null || data.events === null);

  const feed = useMemo(() => buildFeed({ events, items, filter: effectiveFilter, query }), [events, items, effectiveFilter, query]);

  // Oturum durumunu backend'den al. Sekme odağı ve görünürlük değişiminde tazele
  useEffect(() => {
    let alive = true;
    const loadUser = () => {
      fetchMe().then((u) => {
        if (alive) setMe(u);
      }).catch(() => {
        if (alive) setMe(null);
      });
    };
    loadUser();

    const onFocus = () => loadUser();
    window.addEventListener("focus", onFocus);
    window.addEventListener("visibilitychange", onFocus);
    return () => {
      alive = false;
      window.removeEventListener("focus", onFocus);
      window.removeEventListener("visibilitychange", onFocus);
    };
  }, []);

  const goTab = (tab: MainTab) => {
    const path = TAB_PATHS[tab];
    if (window.location.pathname !== path) {
      // Sayfa yeniden yüklenmez; Next.js usePathname'i günceller, geri tuşu önceki sekmeye döner.
      window.history.pushState(null, "", path);
    }
    window.scrollTo({ top: 0 });
  };

  const handleFilter = (f: FeedFilter) => {
    const tab = tabForFilter(f);
    setPicked({ tab, filter: f });
    setQuery("");
    goTab(tab);
  };

  const handleTabChange = (tab: MainTab) => {
    setPicked({ tab, filter: TAB_DEFAULT_FILTER[tab] });
    setQuery("");
    goTab(tab);
  };

  // Sayfa içi geçişte (pushState) Next başlığı yenilemez; sekmenin başlığını biz yazarız.
  useEffect(() => {
    document.title = TAB_META[activeTab].title;
  }, [activeTab]);

  // Sağ raydaki kartlar sekme değiştirmek için olay yollar.
  useEffect(() => {
    const onSwitch = (e: Event) => {
      const tab = (e as CustomEvent<MainTab>).detail;
      if (!tab) return;
      setPicked({ tab, filter: TAB_DEFAULT_FILTER[tab] });
      setQuery("");
      if (window.location.pathname !== TAB_PATHS[tab]) window.history.pushState(null, "", TAB_PATHS[tab]);
      window.scrollTo({ top: 0 });
    };
    window.addEventListener("sinop:switch-tab", onSwitch);
    return () => window.removeEventListener("sinop:switch-tab", onSwitch);
  }, []);

  const openAdmin = () => {
    if (loading) return;
    if (isAdmin) setPanelOpen(true);
    else setLoginOpen(true);
  };

  const handleLogout = async () => {
    try {
      await logout();
    } catch {
      // Oturum zaten düşmüş olabilir; arayüz yine de çıkış durumuna geçer.
    }
    setMe(null);
    setPanelOpen(false);
    alert("Yönetici çıkışı yapıldı.");
    window.location.href = "/";
  };

  // Giriş yoksa içerik hiç gösterilmez; oturum henüz bilinmiyorsa boş zemin (içerik sızmasın).
  if (me === null) return <LoginWall />;
  if (me === undefined) return <div className="min-h-screen bg-[#F4F8FA]" aria-busy="true" />;

  const isAdmin = hasAdminRole(me ?? null);

  return (
    <>
      <div className="max-w-[1920px] mx-auto flex min-h-screen w-full lg:px-[5%] overflow-x-clip bg-[#F4F8FA]">
        <Dock
          filter={effectiveFilter}
          onFilter={handleFilter}
          onSecretTrigger={openAdmin}
          onOpenNotifications={() => setNotifOpen(true)}
          me={me}
          events={events}
        />

        <main id="icerik" tabIndex={-1} className="flex-1 min-w-0 w-full border-r border-slate-800/80 p-2.5 xs:p-3 sm:p-6 pb-20 overflow-x-clip">
          <MobileBrand onTrigger={openAdmin} isAdmin={isAdmin} />
          <FeedHeader
            query={query}
            onQuery={setQuery}
            weather={weather}
            pharmacy={data?.pharmacy ?? null}
            pharmacyState={loading ? "loading" : data.pharmacy ? "ok" : data.pharmacyError ? "error" : "none"}
            onOpenNotifications={() => setNotifOpen(true)}
            activeTab={activeTab}
            onTabChange={handleTabChange}
          />

          {/* Giriş yapmamış misafirler için şık vitrin bannerı */}

          {activeTab === "mekan" || !isOn(features, TAB_FEATURE[activeTab]) ? (
            <VenueFeed
              items={items}
              me={me}
              query={query}
            />
          ) : activeTab === "sosyal" ? (
            <ConfessionFeed me={me} />
          ) : activeTab === "oyunlar" ? (
            <Okeye4Feed me={me} />
          ) : activeTab === "ilanlar" ? (
            <MarketplaceFeed me={me} initialQuery={query} />
          ) : activeTab === "kampus" ? (
            <CampusNotesFeed me={me} />
          ) : activeTab === "taksi" ? (
            <SharedTaxiFeed currentUser={me} />
          ) : activeTab === "isler" ? (
            <JobsFeed me={me} />
          ) : activeTab === "dolmus" ? (
            <DolmusFeed />
          ) : (
            <FeedStream feed={feed} loading={loading} backendError={backendError} currentUser={me} />
          )}
        </main>

        <RightRail
          query={query}
          onQuery={setQuery}
          weather={weather}
          pharmacy={data?.pharmacy ?? null}
          pharmacyState={loading ? "loading" : data.pharmacy ? "ok" : data.pharmacyError ? "error" : "none"}
          items={items}
          itemsState={loading ? "loading" : data.items === null ? "error" : "ok"}
          onOpenTaxiLobby={() => handleTabChange("taksi")}
        />
      </div>

      {isAdmin && <AdminFloatingBar onPanel={() => setPanelOpen(true)} onLogout={handleLogout} />}

      {/* 🔔 Canlı Bildirimler Modalı */}
      <NotificationsModal
        isOpen={notifOpen}
        onClose={() => setNotifOpen(false)}
        onNavigateFilter={handleFilter}
      />

      {loginOpen && (
        <AdminLoginModal
          onClose={() => setLoginOpen(false)}
          onSuccess={() => {
            // Modal yalnız ADMIN rolünü doğruladıktan sonra çağırır; dock için tam `Me` yeniden okunur.
            setMe((prev) => (hasAdminRole(prev ?? null) ? prev : { username: "", roles: ["ADMIN"] }));
            setLoginOpen(false);
            setPanelOpen(true);
            fetchMe().then(setMe);
          }}
        />
      )}

      {panelOpen && isAdmin && (
        <AdminPanelModal
          events={events}
          items={items}
          onClose={() => setPanelOpen(false)}
          onChanged={() => router.refresh()}
          onUnauthorized={() => {
            setMe(null);
            setPanelOpen(false);
          }}
        />
      )}
    </>
  );
}
