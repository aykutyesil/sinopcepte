import { describe, expect, it } from "vitest";
import { followingFeed, rankForYou } from "./follow";
import type { Post } from "./posts";

const NOW = Date.parse("2026-12-15T12:00:00Z");
const post = (id: string, author: string, hoursAgo: number, likes = 0): Post => ({
  id,
  authorHandle: author,
  authorAvatar: "kedi",
  body: id,
  createdAt: new Date(NOW - hoursAgo * 3_600_000).toISOString(),
  mine: false,
  parentId: null,
  likes,
  reposts: 0,
  replies: 0,
  liked: false,
  reposted: false,
});

describe("rankForYou", () => {
  it("puts a liked post above a newer quiet one, but old posts sink", () => {
    const r = rankForYou([post("yeni", "a", 1), post("begenilen", "b", 3, 10), post("eski", "c", 100, 10)], NOW);
    expect(r.map((p) => p.id)).toEqual(["begenilen", "yeni", "eski"]);
  });
});

describe("followingFeed", () => {
  it("keeps followed and own posts, newest first, case-insensitive", () => {
    const r = followingFeed([post("1", "Ali", 5), post("2", "veli", 1), post("3", "ben", 2), post("4", "yabanci", 0)], ["ali", "veli"], "ben");
    expect(r.map((p) => p.id)).toEqual(["2", "3", "1"]);
  });

  it("is empty when following nobody and not signed in", () => {
    expect(followingFeed([post("1", "ali", 1)], [], null)).toEqual([]);
  });
});
