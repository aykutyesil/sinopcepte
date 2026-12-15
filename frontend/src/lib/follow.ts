// Takip: /api/users/{handle}/follow (sayılar herkese açık; takip et/bırak giriş ister), /api/me/following.
import { csrfHeaders, errorMessage } from "./jobs";
import type { Post } from "./posts";

export interface FollowStats {
  followers: number;
  following: number;
  followedByMe: boolean;
}

const url = (handle: string) => `/api/users/${encodeURIComponent(handle)}/follow`;

export async function fetchFollowStats(handle: string): Promise<FollowStats> {
  const res = await fetch(url(handle), { credentials: "same-origin", cache: "no-store" });
  if (!res.ok) throw new Error(await errorMessage(res, "Takip bilgisi alınamadı."));
  return res.json();
}

export async function setFollowing(handle: string, on: boolean): Promise<FollowStats> {
  const res = await fetch(url(handle), {
    method: on ? "PUT" : "DELETE",
    credentials: "same-origin",
    headers: await csrfHeaders(false),
  });
  if (!res.ok) throw new Error(await errorMessage(res, on ? "Takip edilemedi." : "Takip bırakılamadı."));
  return res.json();
}

export async function fetchFollowingHandles(): Promise<string[]> {
  const res = await fetch("/api/me/following", { credentials: "same-origin", cache: "no-store" });
  if (!res.ok) throw new Error(await errorMessage(res, "Takip listesi alınamadı."));
  return res.json();
}

/**
 * "Sana özel" sırası: etkileşim çok olan öne çıkar, eskidikçe geri düşer
 * (Hacker News benzeri: (etkileşim + 1) / (saat + 2)^1.5). Yanıtlar akışta gösterilmez.
 */
export function rankForYou(posts: readonly Post[], now = Date.now()): Post[] {
  const score = (p: Post) => {
    const hours = Math.max(0, (now - new Date(p.createdAt).getTime()) / 3_600_000);
    return (p.likes + 2 * p.reposts + p.replies + 1) / Math.pow(hours + 2, 1.5);
  };
  return [...posts].sort((a, b) => score(b) - score(a));
}

/** "Takip ediliyor": takip ettiklerin ve kendi paylaşımların, en yeni üstte. */
export function followingFeed(posts: readonly Post[], following: readonly string[], myHandle?: string | null): Post[] {
  const set = new Set(following.map((h) => h.toLocaleLowerCase("tr-TR")));
  if (myHandle) set.add(myHandle.toLocaleLowerCase("tr-TR"));
  return posts
    .filter((p) => set.has(p.authorHandle.toLocaleLowerCase("tr-TR")))
    .sort((a, b) => b.createdAt.localeCompare(a.createdAt));
}
