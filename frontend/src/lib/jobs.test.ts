import { afterEach, describe, expect, it, vi } from "vitest";
import { createJob, fetchJobs, timeAgo, waNumber } from "./jobs";

describe("waNumber", () => {
  it("converts Turkish numbers to wa.me form", () => {
    expect(waNumber("0532 123 45 67")).toBe("905321234567");
    expect(waNumber("5321234567")).toBe("905321234567");
    expect(waNumber("+90 532 123 45 67")).toBe("905321234567");
  });
  it("returns null for empty or broken numbers", () => {
    expect(waNumber(null)).toBeNull();
    expect(waNumber("123")).toBeNull();
  });
});

describe("timeAgo", () => {
  const now = Date.parse("2026-12-11T12:00:00Z");
  it("formats minutes, hours and days", () => {
    expect(timeAgo("2026-12-11T11:59:40Z", now)).toBe("az önce");
    expect(timeAgo("2026-12-11T11:55:00Z", now)).toBe("5 dk önce");
    expect(timeAgo("2026-12-11T09:00:00Z", now)).toBe("3 sa önce");
    expect(timeAgo("2026-12-09T12:00:00Z", now)).toBe("2 gün önce");
  });
});

describe("api", () => {
  afterEach(() => vi.unstubAllGlobals());

  it("fetchJobs sends filters as query params", async () => {
    const fetchMock = vi.fn().mockResolvedValue(new Response("[]", { status: 200 }));
    vi.stubGlobal("fetch", fetchMock);
    await fetchJobs({ kind: "ariyorum", category: "tesisat", q: "kaçak" });
    expect(String(fetchMock.mock.calls[0][0])).toBe("/api/jobs?kind=ariyorum&category=tesisat&q=ka%C3%A7ak");
  });

  it("createJob surfaces the backend error message", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(
      new Response(JSON.stringify({ error: "İletişim numarası zorunlu." }), { status: 400 }),
    ));
    await expect(createJob({ kind: "hizmet", category: "tesisat", title: "Su tesisatçısıyım" }))
      .rejects.toThrow("İletişim numarası zorunlu.");
  });

  it("createJob maps 401 to a login message", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(new Response("", { status: 401 })));
    await expect(createJob({ kind: "ariyorum", category: "temizlik", title: "Temizlikçi arıyorum" }))
      .rejects.toThrow("giriş yapmalısın");
  });
});
