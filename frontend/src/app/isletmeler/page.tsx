import type { Metadata } from "next";
import { Suspense } from "react";
import { redirect } from "next/navigation";
import { BusinessPage } from "@/components/business/BusinessPage";
import { loadFeatures } from "@/lib/server-api";

const META = {
  title: "İşletmeler için | SinopCepte",
  description: "Sinop'taki işletmeni SinopCepte'de öne çıkar, Google Haritalar'da doğru konum ve bilgilerle görün.",
};

async function isOpen() {
  return (await loadFeatures()).business === true;
}

export async function generateMetadata(): Promise<Metadata> {
  return (await isOpen()) ? { ...META, openGraph: META } : {};
}

async function Gate() {
  if (!(await isOpen())) redirect("/");
  return <BusinessPage />;
}

export default function IsletmelerPage() {
  return (
    <Suspense fallback={null}>
      <Gate />
    </Suspense>
  );
}
