import type { Metadata } from "next";
import { PortalPage } from "@/components/PortalPage";

export const metadata: Metadata = {
  title: "Sosyal akış ve itiraflar | SinopCepte",
  description: "Sinop'ta neler konuşuluyor: sosyal akış ve anonim itiraflar.",
};

export default function SosyalPage() {
  return <PortalPage />;
}
