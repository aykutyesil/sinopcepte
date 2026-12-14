import { describe, expect, it } from "vitest";
import { TAB_PATHS, tabForFilter, tabForPath } from "./tabs";

describe("sekme adresleri", () => {
  it("her sekme kendi adresine gidip geri çözülür", () => {
    for (const [tab, path] of Object.entries(TAB_PATHS)) expect(tabForPath(path)).toBe(tab);
  });
  it("sondaki eğik çizgi ve bilinmeyen yol mekana düşer", () => {
    expect(tabForPath("/taksi/")).toBe("taksi");
    expect(tabForPath("/yok")).toBe("mekan");
    expect(tabForPath(null)).toBe("mekan");
  });
  it("filtre doğru sekmeyi seçer", () => {
    expect(tabForFilter("itiraf")).toBe("sosyal");
    expect(tabForFilter("okeye4")).toBe("oyunlar");
    expect(tabForFilter("all")).toBe("mekan");
  });
});
