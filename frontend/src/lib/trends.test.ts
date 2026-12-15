import { describe, expect, it } from "vitest";
import { extractTrends, matchesQuery } from "./trends";

describe("extractTrends", () => {
  it("ranks hashtags by number of posts, case-insensitive, once per post", () => {
    const r = extractTrends(["#hamsilos çok güzel #Hamsilos", "#hamsilos yine", "#konser bu akşam"]);
    expect(r[0]).toEqual({ term: "#hamsilos", count: 2 });
    expect(r[1]).toEqual({ term: "#konser", count: 1 });
  });

  it("falls back to words that appear in at least two posts, skipping stop words", () => {
    const r = extractTrends(["Kalede konser var ve çok güzel", "konser saat kaçta", "bir şey yok"]);
    expect(r).toEqual([{ term: "Konser", count: 2 }]);
  });

  it("returns nothing for an empty feed", () => {
    expect(extractTrends([])).toEqual([]);
  });
});

describe("matchesQuery", () => {
  it("matches Turkish case and ignores a leading #", () => {
    expect(matchesQuery("İskele'de buluşalım", "iskele")).toBe(true);
    expect(matchesQuery("#Hamsilos gün batımı", "#hamsilos")).toBe(true);
    expect(matchesQuery("kale", "deniz")).toBe(false);
    expect(matchesQuery("her şey", "  ")).toBe(true);
  });
});
