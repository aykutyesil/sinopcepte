import { describe, expect, it } from "vitest";
import { FILTER_FEATURE, TAB_FEATURE, isOn } from "./features";

describe("isOn", () => {
  it("bayraksız sekme her zaman açık", () => {
    expect(isOn({}, FILTER_FEATURE.mekan)).toBe(true);
    expect(isOn({}, TAB_FEATURE.dolmus)).toBe(true);
  });
  it("yüklenmemiş bayrak kapalı sayılır", () => {
    expect(isOn({}, FILTER_FEATURE.isler)).toBe(false);
  });
  it("açık bayrak açık", () => {
    expect(isOn({ jobs: true }, TAB_FEATURE.isler)).toBe(true);
    expect(isOn({ jobs: false }, "jobs")).toBe(false);
  });
});
