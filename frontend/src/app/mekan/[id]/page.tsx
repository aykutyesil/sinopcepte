import type { Metadata } from "next";
import { Suspense } from "react";
import { notFound } from "next/navigation";
import { loadPortalData, loadVenueProfile } from "@/lib/server-api";
import { getVenueProfileById, type MenuItem } from "@/lib/venue-profile";
import { VenueProfileClient } from "@/components/venue/VenueProfileClient";
import type { Item } from "@/lib/types";

export async function generateMetadata({ params }: { params: Promise<{ id: string }> }): Promise<Metadata> {
  const { id } = await params;
  const data = await loadPortalData();
  const profile = getVenueProfileById(decodeURIComponent(id), data.items || []);
  if (!profile) return { title: "Mekan bulunamadı | SinopCepte" };
  const title = `${profile.title}, ${profile.location} | SinopCepte`;
  const description = profile.desc;
  return { title, description, openGraph: { title, description } };
}

export default function VenuePage({
  params,
}: {
  params: Promise<{ id: string }>;
}) {
  return (
    <Suspense
      fallback={
        <div className="min-h-screen bg-[#F4F8FA] flex items-center justify-center text-sm text-[#45636F]" role="status">
          Mekan yükleniyor
        </div>
      }
    >
      <VenueContent paramsPromise={params} />
    </Suspense>
  );
}

async function VenueContent({
  paramsPromise,
}: {
  paramsPromise: Promise<{ id: string }>;
}) {
  const { id } = await paramsPromise;
  const decoded = decodeURIComponent(id);
  const portalData = await loadPortalData();
  const items = portalData.items || [];
  const events = portalData.events || [];

  const profile = getVenueProfileById(decoded, items);
  if (!profile) {
    notFound();
  }

  const baseItem: Item = items.find((i) => i.id === profile.itemId) || {
    id: profile.itemId,
    category: profile.category,
    title: profile.title,
    badge: profile.badge,
    location: profile.location,
    desc: profile.desc,
    phone: profile.phone,
    wa: profile.wa,
    rating: profile.rating,
    mapUrl: profile.mapUrl,
  };

  // Sahip, menü ve fotoğraflar katalogda yok; mekanın kendi kaydından gelir.
  const server = await loadVenueProfile(profile.itemId);
  const menu: MenuItem[] = (server?.menu ?? []).map((m, i) => ({
    id: m.id ?? `menu-${i}`,
    category: m.category || "Genel",
    name: m.name,
    price: m.price,
    desc: m.desc ?? undefined,
    image: m.image ?? undefined,
  }));
  const matchingItem = {
    ...baseItem,
    ...(server ? { ownerHandle: server.ownerHandle, menu, photos: server.photos } : {}),
  } as Item;
  const fullProfile = server
    ? {
        ...profile,
        ownerHandle: server.ownerHandle ?? profile.ownerHandle,
        menu: menu.length ? menu : profile.menu,
        photos: server.photos?.length ? server.photos : profile.photos,
      }
    : profile;

  return (
    <VenueProfileClient
      item={matchingItem}
      initialProfile={fullProfile}
      allItems={items}
      allEvents={events}
    />
  );
}
