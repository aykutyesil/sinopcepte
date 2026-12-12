import { afterEach, describe, expect, it, vi } from "vitest";
import { createPost, fetchPosts } from "./posts";

afterEach(() => vi.unstubAllGlobals());

describe("posts client", () => {
  it("fetchPosts reads /api/posts", async () => {
    const fetchMock = vi.fn().mockResolvedValue(new Response("[]", { status: 200 }));
    vi.stubGlobal("fetch", fetchMock);
    expect(await fetchPosts()).toEqual([]);
    expect(String(fetchMock.mock.calls[0][0])).toBe("/api/posts");
  });

  it("createPost surfaces the backend error", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(
      new Response(JSON.stringify({ error: "Boş gönderi paylaşılamaz." }), { status: 400 }),
    ));
    await expect(createPost(" ")).rejects.toThrow("Boş gönderi paylaşılamaz.");
  });
});
