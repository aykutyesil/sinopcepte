import { describe, expect, it } from "vitest";
import { formatPrice } from "./price";

describe("formatPrice", () => {
  it("adds the lira sign once", () => {
    expect(formatPrice("450")).toBe("450 ₺");
    expect(formatPrice("450 TL")).toBe("450 ₺");
    expect(formatPrice("₺450")).toBe("450 ₺");
    expect(formatPrice("450 ₺")).toBe("450 ₺");
  });

  it("formats thousands and kuruş the Turkish way", () => {
    expect(formatPrice("1250")).toBe("1.250 ₺");
    expect(formatPrice("1.250")).toBe("1.250 ₺");
    expect(formatPrice("1250.5")).toBe("1.250,50 ₺");
    expect(formatPrice("1.250,50")).toBe("1.250,50 ₺");
  });

  it("leaves non-numbers and blanks alone", () => {
    expect(formatPrice("Sorunuz")).toBe("Sorunuz");
    expect(formatPrice("")).toBe("");
    expect(formatPrice(undefined)).toBe("");
  });
});
