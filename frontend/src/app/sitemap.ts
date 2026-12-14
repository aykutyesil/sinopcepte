import type { MetadataRoute } from "next";
import { tabEnabled } from "@/components/TabRoute";
import type { MainTab } from "@/components/FeedHeader";
import { loadFeatures, siteUrl } from "@/lib/server-api";
import { TAB_PATHS } from "@/lib/tabs";

// Yalnız açık sayfalar listelenir; kapalı özelliklerin adresleri hiç görünmez.
export default async function sitemap(): Promise<MetadataRoute.Sitemap> {
  const base = siteUrl();
  const tabs = Object.keys(TAB_PATHS) as MainTab[];
  const open = await Promise.all(tabs.map(async (t) => ((await tabEnabled(t)) ? TAB_PATHS[t] : null)));
  const business = (await loadFeatures()).business === true;
  const paths = [...open.filter((p): p is string => p !== null), ...(business ? ["/isletmeler"] : []), "/kvkk"];
  return paths.map((p) => ({ url: `${base}${p === "/" ? "" : p}` || base, changeFrequency: "daily" }));
}
