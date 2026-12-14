import type { Metadata } from "next";
import { PortalPage } from "@/components/PortalPage";

export const metadata: Metadata = {
  title: "İş ilanları ve ustalar | SinopCepte",
  description: "Sinop'ta iş ilanları, part-time işler ve usta arayanlar.",
};

export default function IslerPage() {
  return <PortalPage />;
}
