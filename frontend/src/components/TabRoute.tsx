import type { Metadata } from "next";
import { Suspense } from "react";
import { redirect } from "next/navigation";
import type { MainTab } from "./FeedHeader";
import { PortalPage } from "./PortalPage";
import { TAB_FEATURE, isOn } from "@/lib/features";
import { loadFeatures } from "@/lib/server-api";
import { TAB_META } from "@/lib/tabs";

/** Sekme açık mı? Bayrağı olmayan sekme (dolmuş) hep açık; bayraklar admin panelinden tek yerden açılır. */
export async function tabEnabled(tab: MainTab): Promise<boolean> {
  const key = TAB_FEATURE[tab];
  return key === undefined || isOn(await loadFeatures(), key);
}

/**
 * Bir sekme sayfasının metadata'sı ve gövdesi. Özellik kapalıyken sayfa ana sayfaya yönlenir
 * ve kendi başlık/açıklaması üretilmez.
 */
export function tabRoute(tab: MainTab) {
  async function generateMetadata(): Promise<Metadata> {
    if (!(await tabEnabled(tab))) return {};
    const { title, description } = TAB_META[tab];
    return { title, description, openGraph: { title, description } };
  }
  async function Gate() {
    if (!(await tabEnabled(tab))) redirect("/");
    return null;
  }
  function Page() {
    // Bayrak kontrolü Suspense içinde: sayfa iskeleti hemen gelir, kontrol akışta biter.
    return (
      <>
        <Suspense fallback={null}>
          <Gate />
        </Suspense>
        <PortalPage />
      </>
    );
  }
  return { generateMetadata, Page };
}
