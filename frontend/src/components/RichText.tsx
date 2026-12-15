"use client";

import { createContext, useContext } from "react";
import Link from "next/link";
import { tokenize } from "@/lib/richtext";

/** #etikete tıklanınca ne olsun (akışta: aramaya yaz). Sağlanmazsa etiket düz yazı gibi durur. */
export const TagClickContext = createContext<((tag: string) => void) | null>(null);

/** Gönderi metni: #etiketler aramayı açar, @etiketler profile gider. */
export function RichText({ text }: { text: string }) {
  const onTag = useContext(TagClickContext);
  return (
    <>
      {tokenize(text).map((t, i) =>
        t.kind === "text" ? (
          <span key={i}>{t.text}</span>
        ) : t.kind === "mention" ? (
          <Link key={i} href={`/u/${encodeURIComponent(t.handle)}`} className="font-semibold text-[#0E6E8C] hover:underline" onClick={(e) => e.stopPropagation()}>
            {t.text}
          </Link>
        ) : onTag ? (
          <button
            key={i}
            type="button"
            onClick={(e) => {
              e.stopPropagation();
              onTag(t.tag);
            }}
            className="font-semibold text-[#0E6E8C] hover:underline"
          >
            {t.text}
          </button>
        ) : (
          <span key={i} className="font-semibold text-[#0E6E8C]">
            {t.text}
          </span>
        ),
      )}
    </>
  );
}
