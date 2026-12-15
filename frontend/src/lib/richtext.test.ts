import { describe, expect, it } from "vitest";
import { mentionAtCursor, tokenize } from "./richtext";

describe("tokenize", () => {
  it("splits tags and mentions, keeps text and punctuation", () => {
    expect(tokenize("Selam @Ali, #Hamsilos yürüyüşü!")).toEqual([
      { kind: "text", text: "Selam " },
      { kind: "mention", text: "@Ali", handle: "ali" },
      { kind: "text", text: ", " },
      { kind: "tag", text: "#Hamsilos", tag: "#Hamsilos" },
      { kind: "text", text: " yürüyüşü!" },
    ]);
  });

  it("ignores emails, mid-word hashes and too-short mentions", () => {
    expect(tokenize("ben@site.com a#b @ab")).toEqual([{ kind: "text", text: "ben@site.com a#b @ab" }]);
  });

  it("drops a trailing dot from a mention at sentence end", () => {
    expect(tokenize("gel @veli.")).toEqual([
      { kind: "text", text: "gel " },
      { kind: "mention", text: "@veli", handle: "veli" },
      { kind: "text", text: "." },
    ]);
  });
});

describe("mentionAtCursor", () => {
  it("finds the half-typed handle before the cursor", () => {
    expect(mentionAtCursor("selam @os", 9)).toEqual({ start: 6, prefix: "os" });
    expect(mentionAtCursor("mail@x", 6)).toBeNull();
    expect(mentionAtCursor("selam", 5)).toBeNull();
  });
});
