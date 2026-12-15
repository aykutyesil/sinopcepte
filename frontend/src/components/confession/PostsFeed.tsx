"use client";

import { useCallback, useEffect, useState } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { avatarEmoji } from "@/lib/avatars";
import { timeAgo } from "@/lib/jobs";
import {
  POST_MAX,
  createPost,
  deletePost,
  fetchPosts,
  fetchReplies,
  replyToPost,
  toggleLike,
  toggleRepost,
  type Post,
} from "@/lib/posts";
import type { AuthUser } from "@/lib/types";
import { ListSkeleton } from "../ui";
import { matchesQuery } from "@/lib/trends";
import { fetchFollowingHandles, followingFeed, rankForYou } from "@/lib/follow";
import { Icon } from "../icons";
import { RichText } from "../RichText";
import { mentionAtCursor } from "@/lib/richtext";

/** Twitter tarzı akış: üstte yazma kutusu, altında zaman sıralı isimli gönderiler. */
export type FeedMode = "foryou" | "following";

export function PostsFeed({ me, query = "", mode = "foryou" }: { me?: AuthUser | null; query?: string; mode?: FeedMode }) {
  const [following, setFollowingList] = useState<string[] | null>(null);
  useEffect(() => {
    if (mode !== "following" || !me) return;
    fetchFollowingHandles()
      .then(setFollowingList)
      .catch(() => setFollowingList([]));
  }, [mode, me]);
  const [posts, setPosts] = useState<Post[] | null>(null);
  const [loadError, setLoadError] = useState(false);
  const [body, setBody] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const load = useCallback(() => {
    fetchPosts()
      .then((p) => {
        setPosts(p);
        setLoadError(false);
      })
      .catch(() => setLoadError(true));
  }, []);

  useEffect(load, [load]);

  // Bildirimden gelindiyse (/sosyal#post-...) o gönderiye kaydır.
  useEffect(() => {
    if (!posts) return;
    const go = () => {
      if (!window.location.hash.startsWith("#post-")) return;
      const el = document.getElementById(window.location.hash.slice(1));
      if (!el) return;
      el.scrollIntoView({ block: "center" });
      el.classList.add("bg-[#E8F0F3]");
      setTimeout(() => el.classList.remove("bg-[#E8F0F3]"), 2500);
    };
    go();
    window.addEventListener("hashchange", go);
    return () => window.removeEventListener("hashchange", go);
  }, [posts]);

  // @ yazarken öneri: akışta görülen rumuzlar.
  const [cursor, setCursor] = useState(0);
  const typing = mentionAtCursor(body, cursor);
  const suggestions =
    typing && posts
      ? [...new Set(posts.map((p) => p.authorHandle))]
          .filter((h) => h !== me?.username && h.toLowerCase().startsWith(typing.prefix))
          .slice(0, 5)
      : [];
  const pickMention = (h: string) => {
    if (!typing) return;
    const next = `${body.slice(0, typing.start)}@${h} ${body.slice(cursor)}`;
    setBody(next);
    setCursor(typing.start + h.length + 2);
  };

  const left = POST_MAX - body.length;

  const visible = (() => {
    if (!posts) return [];
    const base = mode === "following" ? followingFeed(posts, following ?? [], me?.username) : rankForYou(posts);
    return base.filter((p) => matchesQuery(`${p.body} ${p.authorHandle}`, query));
  })();

  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!body.trim() || busy) return;
    setBusy(true);
    setError(null);
    try {
      const p = await createPost(body.trim());
      setPosts((prev) => [p, ...(prev ?? [])]);
      setBody("");
    } catch (err) {
      setError(err instanceof Error ? err.message : "Gönderi paylaşılamadı.");
    } finally {
      setBusy(false);
    }
  };

  const remove = async (id: string) => {
    try {
      await deletePost(id);
      setPosts((prev) => (prev ?? []).filter((p) => p.id !== id));
    } catch (err) {
      setError(err instanceof Error ? err.message : "Gönderi silinemedi.");
    }
  };

  return (
    <div className="bg-[#FFFFFF]">
      {me ? (
        <form onSubmit={submit} className="flex gap-3 p-3 sm:p-4 border-b border-slate-800/80">
          <div className="w-10 h-10 rounded-full bg-slate-800 border border-slate-700 flex items-center justify-center text-lg shrink-0">
            {avatarEmoji(me.avatar)}
          </div>
          <div className="flex-1 min-w-0">
            <label htmlFor="post-body" className="sr-only">
              Gönderi yaz
            </label>
            <textarea
              id="post-body"
              rows={2}
              maxLength={POST_MAX}
              value={body}
              onChange={(e) => {
                setBody(e.target.value);
                setCursor(e.target.selectionStart ?? e.target.value.length);
              }}
              onSelect={(e) => setCursor(e.currentTarget.selectionStart ?? 0)}
              placeholder="Napisin la?"
              className="w-full bg-transparent text-lg text-white placeholder-slate-500 focus:outline-hidden resize-none pt-1.5"
            />
            {suggestions.length > 0 && (
              <ul className="mb-2 overflow-hidden rounded-xl border border-[#D6E4EA] bg-[#FFFFFF]" aria-label="Etiketlenecek kişi">
                {suggestions.map((h) => (
                  <li key={h}>
                    <button
                      type="button"
                      onMouseDown={(e) => e.preventDefault()}
                      onClick={() => pickMention(h)}
                      className="block w-full px-3 py-2 text-left text-sm font-semibold text-[#0B3A4A] hover:bg-[#F4F8FA]"
                    >
                      @{h}
                    </button>
                  </li>
                ))}
              </ul>
            )}
            {error && <p className="text-xs text-rose-300 mb-1.5">{error}</p>}
            <div className="flex items-center justify-end gap-3 pt-2 border-t border-slate-800/80">
              <span className={`text-xs tabular-nums ${left < 20 ? "text-rose-300" : "text-slate-500"}`}>{left}</span>
              <button
                type="submit"
                disabled={busy || !body.trim()}
                className="px-4 py-1.5 rounded-full disabled:opacity-40 font-bold text-sm transition bg-[#0B3A4A] hover:bg-[#0E4A5E] text-[#fff]"
              >
                {busy ? "Paylaşılıyor..." : "Paylaş"}
              </button>
            </div>
          </div>
        </form>
      ) : (
        <div className="p-4 border-b border-slate-800/80 text-sm text-slate-300 flex items-center justify-between gap-3">
          <span>Napisin la? Yazmak için giriş yap.</span>
          <Link href="/giris" className="px-4 py-1.5 rounded-full font-bold text-sm shrink-0 bg-[#0B3A4A] hover:bg-[#0E4A5E] text-[#fff]">
            Giriş yap
          </Link>
        </div>
      )}

      {loadError ? (
        <div className="p-8 text-center text-sm text-slate-400">
          Gönderiler yüklenemedi.{" "}
          <button type="button" onClick={load} className="text-rose-300 hover:underline">
            Tekrar dene
          </button>
        </div>
      ) : posts === null || (mode === "following" && following === null) ? (
        <ListSkeleton />
      ) : visible.length === 0 ? (
        <div className="px-8 py-12 text-center">
          {mode === "following" ? (
            <>
              <p className="font-display text-lg font-bold text-[#0B3A4A]">
                {following && following.length > 0 ? "Takip ettiklerin henüz bir şey yazmadı" : "Henüz kimseyi takip etmiyorsun"}
              </p>
              <p className="mt-1 text-sm text-[#45636F]">Sana özel&apos;de bir adına dokun, profilinden takip et. Paylaşımları burada görünür.</p>
            </>
          ) : query.trim() ? (
            <p className="text-sm text-[#45636F]">&ldquo;{query.trim()}&rdquo; geçen paylaşım yok.</p>
          ) : (
            <p className="text-sm text-[#45636F]">Henüz gönderi yok. İlk sen yaz.</p>
          )}
        </div>
      ) : (
        <ul>
          {visible.map((p) => (
            <PostRow
              key={p.id}
              post={p}
              me={me}
              onChange={(u) => setPosts((prev) => (prev ?? []).map((x) => (x.id === u.id ? u : x)))}
              onRemove={remove}
            />
          ))}
        </ul>
      )}
    </div>
  );
}

function Avatar({ avatar }: { avatar: string }) {
  return (
    <div className="w-10 h-10 rounded-full bg-slate-800 border border-slate-700 flex items-center justify-center text-lg shrink-0">
      {avatarEmoji(avatar)}
    </div>
  );
}

/** Tek gönderi: metin, beğeni / repost / yanıt düğmeleri ve açılır yanıt dizisi. */
function PostRow({
  post,
  me,
  onChange,
  onRemove,
  reply = false,
}: {
  post: Post;
  me?: AuthUser | null;
  onChange: (p: Post) => void;
  onRemove: (id: string) => void;
  reply?: boolean;
}) {
  const router = useRouter();
  const [open, setOpen] = useState(false);
  const [replies, setReplies] = useState<Post[] | null>(null);
  const [text, setText] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const needLogin = () => {
    if (me) return false;
    router.push("/giris");
    return true;
  };

  // Animasyon yalnız tıklanınca (sayfa açılırken beğenilmişler zıplamasın); sayaç anında değişir, sunucu yanıtı düzeltir.
  const [fx, setFx] = useState<{ kind: "like" | "repost"; n: number } | null>(null);
  const act = async (fn: (id: string) => Promise<Post>, kind: "like" | "repost") => {
    if (needLogin()) return;
    const on = kind === "like" ? !post.liked : !post.reposted;
    if (on) setFx((f) => ({ kind, n: (f?.n ?? 0) + 1 }));
    onChange(
      kind === "like"
        ? { ...post, liked: on, likes: post.likes + (on ? 1 : -1) }
        : { ...post, reposted: on, reposts: post.reposts + (on ? 1 : -1) },
    );
    try {
      onChange(await fn(post.id));
    } catch (e) {
      onChange(post);
      setError(e instanceof Error ? e.message : "İşlem yapılamadı.");
    }
  };

  const toggleOpen = () => {
    const next = !open;
    setOpen(next);
    if (next && replies === null && !reply) fetchReplies(post.id).then(setReplies).catch(() => setReplies([]));
  };

  const sendReply = async (e: React.FormEvent) => {
    e.preventDefault();
    if (needLogin() || !text.trim() || busy) return;
    setBusy(true);
    setError(null);
    try {
      const r = await replyToPost(post.id, text.trim());
      setReplies((prev) => [...(prev ?? []), r]);
      onChange({ ...post, replies: post.replies + 1 });
      setText("");
    } catch (err) {
      setError(err instanceof Error ? err.message : "Yanıt gönderilemedi.");
    } finally {
      setBusy(false);
    }
  };

  const btn = "flex min-w-14 items-center gap-0.5 text-[13px] text-[#45636F] transition";

  return (
    <li id={reply ? undefined : `post-${post.id}`} className="scroll-mt-24 border-b border-slate-800/80 last:border-b-0">
      <div className="flex gap-3 p-3 sm:p-4 hover:bg-slate-900/40 transition">
        <Avatar avatar={post.authorAvatar} />
        <div className="flex-1 min-w-0">
          <div className="flex items-center gap-1.5 text-sm min-w-0">
            <Link href={`/u/${encodeURIComponent(post.authorHandle)}`} className="font-bold text-white hover:underline truncate">
              @{post.authorHandle}
            </Link>
            <span className="text-slate-500 shrink-0">{timeAgo(post.createdAt)}</span>
            {post.mine && (
              <button type="button" onClick={() => onRemove(post.id)} className="ml-auto text-xs text-slate-500 hover:text-rose-300 shrink-0">
                Sil
              </button>
            )}
          </div>
          <p className="text-[15px] text-slate-100 leading-relaxed whitespace-pre-wrap break-words mt-0.5"><RichText text={post.body} /></p>
          <div className="mt-1 -ml-1.5 flex max-w-sm items-center justify-between">
            {!reply && (
              <button type="button" onClick={toggleOpen} className={`${btn} fx-tap group hover:text-[#0E6E8C]`} aria-expanded={open} aria-label={`Yanıtla, ${post.replies} yanıt`}>
                <span className="rounded-full p-1.5 group-hover:bg-[#0E6E8C]/10"><Icon name="reply" className="h-[18px] w-[18px]" /></span>
                <span className="tabular-nums">{post.replies > 0 ? post.replies : ""}</span>
              </button>
            )}
            <button
              type="button"
              onClick={() => act(toggleRepost, "repost")}
              className={`${btn} fx-tap group ${post.reposted ? "text-[#1F8A5B]" : "hover:text-[#1F8A5B]"}`}
              aria-pressed={post.reposted}
              aria-label={`Yeniden paylaş, ${post.reposts}`}
            >
              <span className="rounded-full p-1.5 group-hover:bg-[#1F8A5B]/10">
                <Icon key={fx?.kind === "repost" ? fx.n : 0} name="repost" className={`h-[18px] w-[18px] ${fx?.kind === "repost" ? "fx-spin" : ""}`} />
              </span>
              <span key={post.reposts} className={`tabular-nums ${fx ? "fx-count" : ""}`}>{post.reposts > 0 ? post.reposts : ""}</span>
            </button>
            <button
              type="button"
              onClick={() => act(toggleLike, "like")}
              className={`${btn} fx-tap group ${post.liked ? "text-[#B02E25]" : "hover:text-[#B02E25]"}`}
              aria-pressed={post.liked}
              aria-label={`Beğen, ${post.likes}`}
            >
              <span className="relative rounded-full p-1.5 group-hover:bg-[#B02E25]/10">
                <Icon
                  key={fx?.kind === "like" ? fx.n : 0}
                  name="heart"
                  className={`h-[18px] w-[18px] ${fx?.kind === "like" ? "fx-pop" : ""}`}
                  fill={post.liked ? "currentColor" : "none"}
                />
                {fx?.kind === "like" && post.liked && <span key={fx.n} className="fx-ring" aria-hidden="true" />}
              </span>
              <span key={post.likes} className={`tabular-nums ${fx ? "fx-count" : ""}`}>{post.likes > 0 ? post.likes : ""}</span>
            </button>
          </div>
          {error && <p className="text-xs text-rose-300 mt-1">{error}</p>}
        </div>
      </div>

      {open && !reply && (
        <div className="pl-6 sm:pl-14 pr-3 pb-3 bg-[#EAF2F5]/60 border-t border-slate-800/60">
          {replies === null ? (
            <p className="py-3 text-xs text-slate-500">Yanıtlar yükleniyor...</p>
          ) : (
            <ul>
              {replies.map((r) => (
                <PostRow
                  key={r.id}
                  post={r}
                  me={me}
                  reply
                  onChange={(u) => setReplies((prev) => (prev ?? []).map((x) => (x.id === u.id ? u : x)))}
                  onRemove={async (id) => {
                    await deletePost(id).catch(() => undefined);
                    setReplies((prev) => (prev ?? []).filter((x) => x.id !== id));
                    onChange({ ...post, replies: Math.max(0, post.replies - 1) });
                  }}
                />
              ))}
            </ul>
          )}
          <form onSubmit={sendReply} className="flex items-center gap-2 pt-2">
            <label htmlFor={`reply-${post.id}`} className="sr-only">
              Yanıt yaz
            </label>
            <input
              id={`reply-${post.id}`}
              value={text}
              maxLength={POST_MAX}
              onChange={(e) => setText(e.target.value)}
              placeholder={`@${post.authorHandle} kişisine yanıt ver`}
              className="flex-1 min-w-0 bg-[#FFFFFF] border border-slate-800 focus:border-rose-500 rounded-full px-4 py-2 text-sm text-white placeholder-slate-500 focus:outline-hidden"
            />
            <button
              type="submit"
              disabled={busy || !text.trim()}
              className="px-4 py-2 rounded-full disabled:opacity-40 font-bold text-sm transition bg-[#0B3A4A] hover:bg-[#0E4A5E] text-[#fff]"
            >
              Yanıtla
            </button>
          </form>
        </div>
      )}
    </li>
  );
}
