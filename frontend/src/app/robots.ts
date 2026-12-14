import type { MetadataRoute } from "next";
import { siteUrl } from "@/lib/server-api";

// Kapalı sekmeler burada adıyla anılmaz (yönlenirler, sitemap'te de yoklar).
export default function robots(): MetadataRoute.Robots {
  return {
    rules: [{ userAgent: "*", allow: "/", disallow: ["/api/", "/profil", "/sifre-sifirla"] }],
    sitemap: `${siteUrl()}/sitemap.xml`,
  };
}
