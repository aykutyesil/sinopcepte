// Twitter tarzı isimli gönderiler (İtiraflar ekranındaki "Feed" sekmesi). Backend: /api/posts
import { csrfHeaders, errorMessage } from "./jobs";

export const POST_MAX = 280;

export interface Post {
  id: string;
  authorHandle: string;
  authorAvatar: string;
  body: string;
  createdAt: string;
  mine: boolean;
  parentId: string | null;
  likes: number;
  reposts: number;
  replies: number;
  liked: boolean;
  reposted: boolean;
}

export async function fetchPosts(): Promise<Post[]> {
  const res = await fetch("/api/posts", { credentials: "same-origin", cache: "no-store" });
  if (!res.ok) throw new Error("Gönderiler yüklenemedi.");
  return (await res.json()) as Post[];
}

export async function createPost(body: string): Promise<Post> {
  const res = await fetch("/api/posts", {
    method: "POST",
    credentials: "same-origin",
    headers: await csrfHeaders(true),
    body: JSON.stringify({ body }),
  });
  if (!res.ok) throw new Error(await errorMessage(res, "Gönderi paylaşılamadı."));
  return (await res.json()) as Post;
}

export async function deletePost(id: string): Promise<void> {
  const res = await fetch(`/api/posts/${encodeURIComponent(id)}`, {
    method: "DELETE",
    credentials: "same-origin",
    headers: await csrfHeaders(false),
  });
  if (!res.ok) throw new Error(await errorMessage(res, "Gönderi silinemedi."));
}

async function send(url: string, body?: unknown): Promise<Post> {
  const res = await fetch(url, {
    method: "POST",
    credentials: "same-origin",
    headers: await csrfHeaders(body !== undefined),
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  if (!res.ok) throw new Error(await errorMessage(res, "İşlem yapılamadı."));
  return (await res.json()) as Post;
}

export const toggleLike = (id: string) => send(`/api/posts/${encodeURIComponent(id)}/like`);
export const toggleRepost = (id: string) => send(`/api/posts/${encodeURIComponent(id)}/repost`);
export const replyToPost = (id: string, body: string) => send(`/api/posts/${encodeURIComponent(id)}/replies`, { body });

export async function fetchReplies(id: string): Promise<Post[]> {
  const res = await fetch(`/api/posts/${encodeURIComponent(id)}/replies`, { credentials: "same-origin", cache: "no-store" });
  if (!res.ok) throw new Error("Yanıtlar yüklenemedi.");
  return (await res.json()) as Post[];
}
