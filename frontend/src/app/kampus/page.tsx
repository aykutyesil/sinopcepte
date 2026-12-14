import type { Metadata } from "next";
import { PortalPage } from "@/components/PortalPage";

export const metadata: Metadata = {
  title: "SNÜ ders notları | SinopCepte",
  description: "Sinop Üniversitesi ders notları ve kampüs paylaşımları.",
};

export default function KampusPage() {
  return <PortalPage />;
}
