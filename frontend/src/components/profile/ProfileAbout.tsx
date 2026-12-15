import Link from "next/link";
import type { PublicProfile } from "@/lib/types";
import { profileCompletion } from "@/lib/profile-details";

function TagList({ title, items }: { title: string; items?: string[] }) {
  if (!items || items.length === 0) return null;
  return (
    <div>
      <h3 className="mb-2 text-sm font-semibold text-[#45636F]">{title}</h3>
      <ul className="flex flex-wrap gap-1.5">
        {items.map((t) => (
          <li key={t} className="rounded-full bg-[#E8F0F3] px-3 py-1 text-sm text-[#0B3A4A]">
            {t}
          </li>
        ))}
      </ul>
    </div>
  );
}

/** Okul/bölüm, hobiler, ilgi alanları, sevdikleri. Hiçbiri yoksa ve profil başkasınınsa hiç çizilmez. */
export function ProfileAbout({ profile, isOwn }: { profile: PublicProfile; isOwn: boolean }) {
  const study = [profile.school, profile.department].filter((x) => x && x.trim()).join(" · ");
  const hasAny =
    !!study || !!profile.hobbies?.length || !!profile.interests?.length || !!profile.likes?.length;
  const { percent, missing } = profileCompletion(profile);

  if (!hasAny && !isOwn) return null;

  return (
    <section className="space-y-5 rounded-2xl border border-[#D6E4EA] bg-[#FFFFFF] p-5">
      {isOwn && (
        <div>
          <div className="mb-1.5 flex items-baseline justify-between gap-3">
            <h2 className="text-sm font-semibold text-[#0B3A4A]">Profilin %{percent} dolu</h2>
            {percent < 100 && (
              <Link href="/profil" className="text-sm font-semibold text-[#0B3A4A] underline-offset-2 hover:underline">
                Tamamla
              </Link>
            )}
          </div>
          <div
            className="h-2 overflow-hidden rounded-full bg-[#E8F0F3]"
            role="progressbar"
            aria-valuenow={percent}
            aria-valuemin={0}
            aria-valuemax={100}
            aria-label="Profil doluluğu"
          >
            <div className="h-full rounded-full bg-[#0B3A4A] transition-[width]" style={{ width: `${percent}%` }} />
          </div>
          {missing.length > 0 && (
            <p className="mt-1.5 text-xs text-[#45636F]">Eksik: {missing.join(", ")}</p>
          )}
        </div>
      )}

      {study && (
        <div>
          <h3 className="mb-1 text-sm font-semibold text-[#45636F]">Okul</h3>
          <p className="text-sm text-[#0B3A4A]">{study}</p>
        </div>
      )}
      <TagList title="Hobiler" items={profile.hobbies} />
      <TagList title="İlgi alanları" items={profile.interests} />
      <TagList title="Sevdikleri" items={profile.likes} />
    </section>
  );
}
