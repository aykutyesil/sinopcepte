import { describe, expect, it } from "vitest";
import { addDetailItem, DETAIL_MAX_ITEMS, profileCompletion } from "./profile-details";

describe("profileCompletion", () => {
  it("is 0 for an empty profile and lists every missing field", () => {
    const r = profileCompletion({});
    expect(r.percent).toBe(0);
    expect(r.missing).toHaveLength(7);
  });

  it("counts filled strings and non-empty lists only", () => {
    const r = profileCompletion({ bio: "Merhaba", school: "  ", hobbies: ["Kale"], interests: [], likes: null });
    expect(r.percent).toBe(29); // 2/7
    expect(r.missing).toContain("Okul");
    expect(r.missing).not.toContain("Hobiler");
  });

  it("is 100 when all fields are filled", () => {
    const full = { bio: "a", instagram: "b", school: "SNÜ", department: "Bilgisayar", hobbies: ["x"], interests: ["y"], likes: ["z"] };
    expect(profileCompletion(full)).toEqual({ percent: 100, missing: [] });
  });
});

describe("addDetailItem", () => {
  it("trims, collapses spaces and skips case-insensitive duplicates", () => {
    expect(addDetailItem(["İnek"], "  inek ")).toEqual(["İnek"]);
    expect(addDetailItem([], "  balık   tutmak ")).toEqual(["balık tutmak"]);
  });

  it("ignores blanks and stops at the item limit", () => {
    const full = Array.from({ length: DETAIL_MAX_ITEMS }, (_, i) => `m${i}`);
    expect(addDetailItem(full, "yeni")).toBe(full);
    expect(addDetailItem([], "   ")).toEqual([]);
  });
});
