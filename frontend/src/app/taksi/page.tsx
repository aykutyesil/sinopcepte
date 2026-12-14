import type { Metadata } from "next";
import { PortalPage } from "@/components/PortalPage";

export const metadata: Metadata = {
  title: "Ortak taksi | SinopCepte",
  description: "Sinop'ta aynı yöne gidenlerle taksiyi paylaş, ücreti böl.",
};

export default function TaksiPage() {
  return <PortalPage />;
}
