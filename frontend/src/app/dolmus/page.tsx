import type { Metadata } from "next";
import { PortalPage } from "@/components/PortalPage";

export const metadata: Metadata = {
  title: "Dolmuş saatleri | SinopCepte",
  description: "Sinop dolmuş hatları ve kalkış saatleri.",
};

export default function DolmusPage() {
  return <PortalPage />;
}
