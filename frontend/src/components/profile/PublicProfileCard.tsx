"use client";

import { useEffect, useState } from "react";
import Link from "next/link";
import { avatarEmoji } from "@/lib/avatars";
import { formatJoinDate } from "@/lib/format";
import type { Item, PublicProfile, AuthUser } from "@/lib/types";
import { instagramUrl, validateInstagram } from "@/lib/validation";
import { getOwnedVenues } from "@/lib/venue-profile";
import { fetchFollowStats, setFollowing, type FollowStats } from "@/lib/follow";
import { fetchMe, isAdmin as checkIsAdmin } from "@/lib/client-api";
import { fetchPosts, type Post } from "@/lib/posts";
import { fetchLobbiesFromBackend, CATEGORY_INFO, type Lobby } from "@/lib/okeye4";
import { SiteShell } from "../SiteShell";
import { Icon } from "../icons";
import { BTN_PRIMARY, BTN_SECONDARY, ListSkeleton } from "../ui";
import { ProfileAbout } from "./ProfileAbout";

interface AdminUserDetail {
  username: string;
  email: string | null;
  phone: string | null;
  role: string;
  checkinVisibility: string;
  anonymousMode: boolean;
  checkinCount: number;
  lobbyCount: number;
  confessionCount: number;
}

/** Rozet şekli N8'de belirlenecek: dize ya da `{label|name|title}` nesnesi savunmacı okunur. */
function badgeLabel(b: unknown): string | null {
  const clean = (t: string) => t.replace(/[\p{Extended_Pictographic}\uFE0F\u200D]/gu, "").trim();
  if (typeof b === "string" && clean(b)) return clean(b);
  if (b && typeof b === "object") {
    const o = b as Record<string, unknown>;
    for (const k of ["label", "name", "title", "key"]) if (typeof o[k] === "string" && clean(o[k] as string)) return clean(o[k] as string);
  }
  return null;
}

function shortDate(iso: string): string {
  const d = new Date(iso);
  return Number.isNaN(d.getTime()) ? "" : d.toLocaleDateString("tr-TR", { day: "numeric", month: "short" });
}

const sameHandle = (a: string | undefined | null, b: string) =>
  !!a && a.replace(/^@/, "").toLowerCase() === b.replace(/^@/, "").toLowerCase();

/** Sinop denizi: kapakta lacivert üstüne açık dalga çizgileri. */
function Cover() {
  return (
    <div className="relative h-36 sm:h-44 overflow-hidden bg-[#0B3A4A]" aria-hidden="true">
      <svg className="absolute inset-0 h-full w-full" viewBox="0 0 600 180" preserveAspectRatio="none">
        {[0, 1, 2, 3, 4, 5].map((i) => (
          <path
            key={i}
            d={`M0 ${70 + i * 20} C 100 ${55 + i * 20}, 200 ${85 + i * 20}, 300 ${70 + i * 20} S 500 ${55 + i * 20}, 600 ${70 + i * 20}`}
            fill="none"
            stroke="#2F6F86"
            strokeOpacity={0.25 + i * 0.1}
            strokeWidth="2"
          />
        ))}
      </svg>
    </div>
  );
}

export function PublicProfileCard({ profile, items = [] }: { profile: PublicProfile; items?: readonly Item[] }) {
  const [currentUser, setCurrentUser] = useState<AuthUser | null>(null);
  const [adminDetail, setAdminDetail] = useState<AdminUserDetail | null>(null);
  const [posts, setPosts] = useState<Post[] | null>(null);
  const [lobbies, setLobbies] = useState<Lobby[] | null>(null);
  const [tab, setTab] = useState<"posts" | "lobbies">("posts");
  const [follow, setFollow] = useState<FollowStats | null>(null);
  const [followBusy, setFollowBusy] = useState(false);
  const [followError, setFollowError] = useState<string | null>(null);

  useEffect(() => {
    let alive = true;
    fetchFollowStats(profile.handle)
      .then((s) => alive && setFollow(s))
      .catch(() => {});
    return () => {
      alive = false;
    };
  }, [profile.handle]);

  const toggleFollow = async () => {
    if (!follow) return;
    setFollowBusy(true);
    setFollowError(null);
    try {
      setFollow(await setFollowing(profile.handle, !follow.followedByMe));
    } catch (e) {
      setFollowError(e instanceof Error ? e.message : "İşlem yapılamadı.");
    } finally {
      setFollowBusy(false);
    }
  };

  useEffect(() => {
    let alive = true;
    fetchMe()
      .then((u) => {
        if (!alive) return;
        setCurrentUser(u);
        if (checkIsAdmin(u)) {
          fetch("/api/admin/users")
            .then((r) => (r.ok ? r.json() : []))
            .then((all: AdminUserDetail[]) => {
              const m = all.find((x) => sameHandle(x.username, profile.handle));
              if (alive && m) setAdminDetail(m);
            })
            .catch(() => {});
        }
      })
      .catch(() => {});
    fetchPosts()
      .then((all) => alive && setPosts(all.filter((p) => !p.parentId && sameHandle(p.authorHandle, profile.handle))))
      .catch(() => alive && setPosts([]));
    fetchLobbiesFromBackend()
      .then((all) => alive && setLobbies(all.filter((l) => sameHandle(l.host.handle, profile.handle))))
      .catch(() => alive && setLobbies([]));
    return () => {
      alive = false;
    };
  }, [profile.handle]);

  const isOwn = sameHandle(currentUser?.handle, profile.handle);
  const joined = formatJoinDate(profile.createdAt);
  const ig = profile.instagram && !validateInstagram(profile.instagram) ? profile.instagram : null;
  const ownedVenues = getOwnedVenues(profile.handle, items);
  const badges = [
    ...(ownedVenues.length > 0 ? ["Mekan işletmecisi"] : []),
    ...(Array.isArray(profile.badges) ? profile.badges : []).map(badgeLabel).filter((b): b is string => !!b),
  ];
  const study = [profile.school, profile.department].filter((x) => x && x.trim()).join(" · ");

  const stats = [
    { n: posts?.length, label: "Paylaşım" },
    { n: lobbies?.length, label: "Okey masası" },
    { n: ownedVenues.length, label: "Mekan" },
    { n: badges.length, label: "Rozet" },
  ];

  const aside = (
    <>
      <ProfileAbout profile={profile} isOwn={isOwn} />
      {ownedVenues.length > 0 && (
        <section className="rounded-2xl border border-[#D6E4EA] bg-[#FFFFFF] p-5">
          <h2 className="mb-3 text-sm font-semibold text-[#0B3A4A]">İşlettiği mekanlar</h2>
          <ul className="space-y-1">
            {ownedVenues.map((v) => (
              <li key={v.itemId}>
                <Link href={`/mekan/${v.itemId}`} className="-mx-2 flex items-center gap-3 rounded-xl px-2 py-2 hover:bg-[#F4F8FA]">
                  <Icon name="venue" className="h-5 w-5 shrink-0 text-[#45636F]" />
                  <span className="min-w-0">
                    <span className="block truncate text-sm font-semibold text-[#0B3A4A]">{v.title}</span>
                    <span className="block truncate text-xs text-[#45636F]">{v.location}</span>
                  </span>
                </Link>
              </li>
            ))}
          </ul>
        </section>
      )}
      <section className="rounded-2xl border border-[#D6E4EA] bg-[#FFFFFF] p-5">
        <h2 className="mb-3 text-sm font-semibold text-[#0B3A4A]">Rozetler</h2>
        {badges.length === 0 ? (
          <p className="text-sm text-[#45636F]">Henüz rozet yok. Check-in yaptıkça ve masa kurdukça gelir.</p>
        ) : (
          <ul className="flex flex-wrap gap-1.5">
            {badges.map((b) => (
              <li key={b} className="inline-flex items-center gap-1.5 rounded-full bg-[#E8F0F3] px-3 py-1 text-sm text-[#0B3A4A]">
                <Icon name="shield" className="h-4 w-4" />
                {b}
              </li>
            ))}
          </ul>
        )}
      </section>
    </>
  );

  return (
    <SiteShell aside={aside}>
      <div className="sticky top-0 z-20 flex items-center gap-4 border-b border-[#D6E4EA] bg-[#F4F8FA]/95 px-4 py-2.5 backdrop-blur">
        <Link href="/sosyal" className="rounded-full p-2 text-[#0B3A4A] hover:bg-[#E8F0F3]" aria-label="Akışa dön">
          <Icon name="arrowLeft" className="h-5 w-5" />
        </Link>
        <div className="min-w-0">
          <p className="truncate font-display text-lg font-bold text-[#0B3A4A]">@{profile.handle}</p>
          <p className="text-xs text-[#45636F]">{posts === null ? "…" : `${posts.length} paylaşım`}</p>
        </div>
      </div>

      <Cover />

      <div className="bg-[#FFFFFF] px-4 pb-4 sm:px-6">
        <div className="flex items-end justify-between gap-3">
          <div
            className="relative z-10 -mt-14 flex h-28 w-28 items-center justify-center rounded-full border-4 border-[#FFFFFF] bg-[#E8F0F3] text-6xl sm:-mt-16 sm:h-32 sm:w-32"
            aria-hidden="true"
          >
            {avatarEmoji(profile.avatar)}
          </div>
          {isOwn ? (
            <Link href="/profil" className={`${BTN_SECONDARY} mt-3 rounded-full`}>
              Profili düzenle
            </Link>
          ) : currentUser && follow ? (
            <button
              type="button"
              onClick={toggleFollow}
              disabled={followBusy}
              aria-pressed={follow.followedByMe}
              className={`${follow.followedByMe ? BTN_SECONDARY : BTN_PRIMARY} mt-3 min-w-28 rounded-full disabled:opacity-60`}
            >
              {follow.followedByMe ? "Takibi bırak" : "Takip et"}
            </button>
          ) : null}
        </div>

        <h1 className="mt-3 break-all font-display text-2xl font-bold text-[#0B3A4A]">@{profile.handle}</h1>
        {profile.bio && <p className="mt-2 whitespace-pre-line break-words text-[15px] leading-relaxed text-[#0B3A4A]">{profile.bio}</p>}

        <ul className="mt-3 flex flex-wrap gap-x-4 gap-y-1.5 text-sm text-[#45636F]">
          {study && (
            <li className="inline-flex items-center gap-1.5">
              <Icon name="campus" className="h-4 w-4" />
              {study}
            </li>
          )}
          <li className="inline-flex items-center gap-1.5">
            <Icon name="pin" className="h-4 w-4" />
            Sinop
          </li>
          {ig && (
            <li>
              <a href={instagramUrl(ig)} target="_blank" rel="noopener noreferrer" className="inline-flex items-center gap-1.5 font-semibold text-[#0B3A4A] hover:underline">
                <Icon name="user" className="h-4 w-4" />@{ig}
              </a>
            </li>
          )}
          {joined && (
            <li className="inline-flex items-center gap-1.5">
              <Icon name="calendar" className="h-4 w-4" />
              {joined} tarihinde katıldı
            </li>
          )}
        </ul>

        {follow && (
          <p className="mt-3 flex gap-4 text-sm text-[#45636F]">
            <span>
              <strong className="font-bold text-[#0B3A4A] tabular-nums">{follow.following}</strong> Takip edilen
            </span>
            <span>
              <strong className="font-bold text-[#0B3A4A] tabular-nums">{follow.followers}</strong> Takipçi
            </span>
          </p>
        )}
        {followError && (
          <p role="alert" className="mt-2 text-sm text-[#B02E25]">
            {followError}
          </p>
        )}

        <dl className="mt-4 grid grid-cols-4 gap-2 border-t border-[#D6E4EA] pt-4">
          {stats.map((s) => (
            <div key={s.label} className="text-center">
              <dt className="text-xs text-[#45636F]">{s.label}</dt>
              <dd className="font-display text-xl font-bold text-[#0B3A4A]">{s.n ?? "–"}</dd>
            </div>
          ))}
        </dl>
      </div>

      {/* Dar ekranda yan sütun yok: hakkında ve rozetler burada. */}
      <div className="space-y-4 p-4 lg:hidden">{aside}</div>

      <div role="tablist" aria-label="Profil içeriği" className="flex border-y border-[#D6E4EA] bg-[#FFFFFF]">
        {(
          [
            ["posts", "Paylaşımlar"],
            ["lobbies", "Okey masaları"],
          ] as const
        ).map(([k, label]) => (
          <button
            key={k}
            type="button"
            role="tab"
            aria-selected={tab === k}
            onClick={() => setTab(k)}
            className={`flex-1 py-3.5 text-sm font-semibold transition hover:bg-[#F4F8FA] ${
              tab === k ? "text-[#0B3A4A] shadow-[inset_0_-3px_0_#0B3A4A]" : "text-[#45636F]"
            }`}
          >
            {label}
          </button>
        ))}
      </div>

      <div className="bg-[#FFFFFF]">
        {tab === "posts" ? (
          posts === null ? (
            <div className="p-4"><ListSkeleton /></div>
          ) : posts.length === 0 ? (
            <Empty text={isOwn ? "Henüz paylaşım yapmadın." : `@${profile.handle} henüz paylaşım yapmadı.`} href={isOwn ? "/sosyal" : undefined} action="İlk paylaşımını yap" />
          ) : (
            <ul>
              {posts.map((p) => (
                <li key={p.id} className="flex gap-3 border-b border-[#D6E4EA] px-4 py-3.5 sm:px-6">
                  <span className="flex h-10 w-10 shrink-0 items-center justify-center rounded-full bg-[#E8F0F3] text-xl" aria-hidden="true">
                    {avatarEmoji(p.authorAvatar)}
                  </span>
                  <div className="min-w-0 flex-1">
                    <p className="text-sm">
                      <span className="font-semibold text-[#0B3A4A]">@{p.authorHandle}</span>
                      <span className="text-[#45636F]"> · {shortDate(p.createdAt)}</span>
                    </p>
                    <p className="mt-0.5 whitespace-pre-line break-words text-[15px] text-[#0B3A4A]">{p.body}</p>
                    <p className="mt-2 flex gap-5 text-xs text-[#45636F]">
                      <span>{p.replies} yanıt</span>
                      <span>{p.likes} beğeni</span>
                    </p>
                  </div>
                </li>
              ))}
            </ul>
          )
        ) : lobbies === null ? (
          <div className="p-4"><ListSkeleton /></div>
        ) : lobbies.length === 0 ? (
          <Empty text={isOwn ? "Henüz okey masası kurmadın." : `@${profile.handle} henüz masa kurmadı.`} href={isOwn ? "/okey" : undefined} action="Masa aç" />
        ) : (
          <ul>
            {lobbies.map((l) => (
              <li key={l.id}>
                <Link href="/okey" className="flex items-center gap-3 border-b border-[#D6E4EA] px-4 py-3.5 hover:bg-[#F4F8FA] sm:px-6">
                  <Icon name="okey" className="h-5 w-5 shrink-0 text-[#45636F]" />
                  <span className="min-w-0 flex-1">
                    <span className="block truncate text-sm font-semibold text-[#0B3A4A]">{l.title}</span>
                    <span className="block truncate text-xs text-[#45636F]">
                      {CATEGORY_INFO[l.category]?.label} · {l.venue} · {l.currentCount}/{l.totalCount}
                    </span>
                  </span>
                  <span className="shrink-0 text-xs text-[#45636F]">{l.status === "open" ? "Açık" : l.status === "filled" ? "Doldu" : "Süresi doldu"}</span>
                </Link>
              </li>
            ))}
          </ul>
        )}
      </div>

      {checkIsAdmin(currentUser) && adminDetail && (
        <section className="m-4 rounded-2xl border border-[#B02E25]/30 bg-[#FFFFFF] p-5 text-sm">
          <h2 className="font-semibold text-[#B02E25]">Yönetici bilgileri</h2>
          <p className="mb-3 text-xs text-[#45636F]">Bu kutuyu yalnız yöneticiler görür.</p>
          <dl className="grid grid-cols-2 gap-x-4 gap-y-2 text-[#0B3A4A]">
            <dt className="text-[#45636F]">E-posta</dt>
            <dd className="break-all">{adminDetail.email || "Kayıtlı değil"}</dd>
            <dt className="text-[#45636F]">Telefon</dt>
            <dd>{adminDetail.phone ? <a href={`tel:${adminDetail.phone}`} className="underline">{adminDetail.phone}</a> : "Kayıtlı değil"}</dd>
            <dt className="text-[#45636F]">Rol</dt>
            <dd>{adminDetail.role === "ADMIN" ? "Yönetici" : "Üye"}</dd>
            <dt className="text-[#45636F]">Check-in görünürlüğü</dt>
            <dd>{adminDetail.checkinVisibility === "HIDDEN" ? "Gizli" : "Herkese açık"}{adminDetail.anonymousMode ? ", anonim mod açık" : ""}</dd>
            <dt className="text-[#45636F]">Check-in / masa / itiraf</dt>
            <dd>{adminDetail.checkinCount} / {adminDetail.lobbyCount} / {adminDetail.confessionCount}</dd>
          </dl>
        </section>
      )}
    </SiteShell>
  );
}

function Empty({ text, href, action }: { text: string; href?: string; action: string }) {
  return (
    <div className="px-6 py-12 text-center">
      <p className="text-sm text-[#45636F]">{text}</p>
      {href && (
        <Link href={href} className="mt-3 inline-block text-sm font-semibold text-[#0B3A4A] underline-offset-2 hover:underline">
          {action}
        </Link>
      )}
    </div>
  );
}
