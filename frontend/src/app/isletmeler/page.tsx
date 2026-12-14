import type { Metadata } from "next";
import { Suspense } from "react";
import { BusinessPage } from "@/components/business/BusinessPage";

export const metadata: Metadata = {
  title: "İşletmeler için | SinopCepte",
  description: "Sinop'taki işletmeni SinopCepte'de öne çıkar, Google Haritalar'da doğru konum ve bilgilerle görün.",
};

export default function IsletmelerPage() {
  return (
    <Suspense fallback={null}>
      <BusinessPage />
    </Suspense>
  );
}
