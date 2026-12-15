"use client";

import { useEffect, useState, type ReactNode } from "react";
import { useRouter } from "next/navigation";
import type { AuthUser } from "@/lib/types";
import { fetchMe } from "@/lib/client-api";
import { TAB_PATHS, tabForFilter } from "@/lib/tabs";
import { Dock } from "./Dock";
import { NotificationsModal } from "./notifications/NotificationsModal";

/** Sekme dışı sayfalar (profil vb.) için sol menülü site kabuğu. */
export function SiteShell({ children, aside }: { children: ReactNode; aside?: ReactNode }) {
  const router = useRouter();
  const [me, setMe] = useState<AuthUser | null | undefined>(undefined);
  const [notifOpen, setNotifOpen] = useState(false);

  useEffect(() => {
    let alive = true;
    fetchMe()
      .then((u) => alive && setMe(u))
      .catch(() => alive && setMe(null));
    return () => {
      alive = false;
    };
  }, []);

  const go = (f: Parameters<typeof tabForFilter>[0]) => router.push(TAB_PATHS[tabForFilter(f)]);

  return (
    <>
      <div className="max-w-[1920px] mx-auto flex min-h-screen w-full lg:px-[5%] bg-[#F4F8FA]">
        <Dock filter={null} onFilter={go} onSecretTrigger={() => router.push("/")} onOpenNotifications={() => setNotifOpen(true)} me={me} />
        <main id="icerik" tabIndex={-1} className="flex-1 min-w-0 pb-24 lg:max-w-[640px] lg:border-r border-[#D6E4EA]">
          {children}
        </main>
        {aside && <aside className="hidden lg:block w-80 xl:w-96 shrink-0 space-y-4 p-5">{aside}</aside>}
      </div>
      <NotificationsModal isOpen={notifOpen} onClose={() => setNotifOpen(false)} onNavigateFilter={go} />
    </>
  );
}
