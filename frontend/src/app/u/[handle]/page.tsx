import type { Metadata } from "next";
import { Suspense } from "react";
import { notFound } from "next/navigation";
import { AuthShell, CARD } from "@/components/auth/ui";
import { PublicProfileCard } from "@/components/profile/PublicProfileCard";
import { loadPortalData, loadPublicProfile } from "@/lib/server-api";
import { normalizeHandle, validateHandle } from "@/lib/validation";

export async function generateMetadata({ params }: PageProps<"/u/[handle]">): Promise<Metadata> {
  const { handle } = await params;
  let h = handle;
  try {
    h = decodeURIComponent(handle);
  } catch {}
  return { title: `@${normalizeHandle(h)} | SinopCepte` };
}

// Parametre çalışma anı verisidir (generateStaticParams yok) → erişim Suspense içinde.
export default function PublicProfilePage({ params }: PageProps<"/u/[handle]">) {
  return (
    <Suspense fallback={<ProfileSkeleton />}>
      {params.then(({ handle }) => (
        <PublicProfileContent raw={handle} />
      ))}
    </Suspense>
  );
}

async function PublicProfileContent({ raw }: { raw: string }) {
  let decoded: string;
  try {
    decoded = decodeURIComponent(raw);
  } catch {
    notFound();
  }
  const handle = normalizeHandle(decoded);
  // Geçersiz ve ayrılmış rumuzlar (ör. admin; backend de ADMIN için 404 döner) backend'e gitmez.
  if (validateHandle(handle)) notFound();

  const [result, portalData] = await Promise.all([
    loadPublicProfile(handle),
    loadPortalData(),
  ]);
  if (result.kind === "not-found") notFound();
  if (result.kind === "error") {
    return (
      <AuthShell wide>
      <div className={`${CARD} text-center space-y-2`}>
        <p className="text-sm text-slate-200 font-bold">Profil şu an yüklenemedi.</p>
        <p className="text-xs text-slate-400">Sunucuya ulaşılamıyor olabilir. Biraz sonra tekrar deneyin.</p>
      </div>
      </AuthShell>
    );
  }
  return <PublicProfileCard profile={result.profile} items={portalData.items || []} />;
}

function ProfileSkeleton() {
  return (
    <div className="min-h-screen bg-[#F4F8FA]" role="status" aria-label="Profil yükleniyor">
      <div className="mx-auto max-w-[640px] space-y-4 p-4">
        <div className="h-44 animate-pulse rounded-2xl bg-[#E3ECF0]" />
        <div className="h-32 animate-pulse rounded-2xl bg-[#E3ECF0]" />
      </div>
    </div>
  );
}
