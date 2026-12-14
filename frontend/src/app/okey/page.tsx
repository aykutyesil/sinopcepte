import type { Metadata } from "next";
import { PortalPage } from "@/components/PortalPage";

export const metadata: Metadata = {
  title: "Okeye 4. aranıyor | SinopCepte",
  description: "Sinop'ta okey masasına eksik oyuncu bul ya da masana oyuncu çağır.",
};

export default function OkeyPage() {
  return <PortalPage />;
}
