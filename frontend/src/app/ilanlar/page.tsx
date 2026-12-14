import type { Metadata } from "next";
import { PortalPage } from "@/components/PortalPage";

export const metadata: Metadata = {
  title: "2. el ve al-sat ilanları | SinopCepte",
  description: "Sinop'ta ikinci el eşya, kitap ve daha fazlası için ilanlar.",
};

export default function IlanlarPage() {
  return <PortalPage />;
}
