"use client";

import { useState } from "react";
import { Label } from "../auth/ui";
import { addDetailItem, DETAIL_MAX_ITEM_LENGTH, DETAIL_MAX_ITEMS } from "@/lib/profile-details";

/** Madde madde liste girişi: yaz, Enter ya da virgülle ekle; × ile çıkar. */
export function DetailListInput({
  id,
  label,
  hint,
  placeholder,
  value,
  onChange,
  disabled,
  error,
}: {
  id: string;
  label: string;
  hint: string;
  placeholder: string;
  value: string[];
  onChange: (v: string[]) => void;
  disabled?: boolean;
  error?: string;
}) {
  const [draft, setDraft] = useState("");
  const full = value.length >= DETAIL_MAX_ITEMS;

  const commit = () => {
    if (!draft.trim()) return;
    onChange(addDetailItem(value, draft));
    setDraft("");
  };

  return (
    <div>
      <Label htmlFor={id}>{label}</Label>
      {value.length > 0 && (
        <ul className="mb-2 flex flex-wrap gap-1.5" aria-label={`${label} listesi`}>
          {value.map((v) => (
            <li key={v} className="inline-flex items-center gap-1 rounded-full bg-[#E8F0F3] py-1 pl-3 pr-1 text-sm text-[#0B3A4A]">
              {v}
              <button
                type="button"
                onClick={() => onChange(value.filter((x) => x !== v))}
                disabled={disabled}
                className="flex h-6 w-6 items-center justify-center rounded-full text-[#45636F] hover:bg-[#D6E4EA] hover:text-[#0B3A4A]"
                aria-label={`${v} maddesini kaldır`}
              >
                ×
              </button>
            </li>
          ))}
        </ul>
      )}
      <div className="flex gap-2">
        <input
          id={id}
          type="text"
          value={draft}
          maxLength={DETAIL_MAX_ITEM_LENGTH}
          onChange={(e) => {
            const v = e.target.value;
            if (v.includes(",")) {
              let next = value;
              for (const part of v.split(",").slice(0, -1)) next = addDetailItem(next, part);
              onChange(next);
              setDraft(v.split(",").pop() ?? "");
            } else setDraft(v);
          }}
          onKeyDown={(e) => {
            if (e.key === "Enter") {
              e.preventDefault();
              commit();
            }
          }}
          onBlur={commit}
          placeholder={full ? `En fazla ${DETAIL_MAX_ITEMS} madde` : placeholder}
          disabled={disabled || full}
          aria-describedby={`${id}Hint${error ? ` ${id}Err` : ""}`}
          aria-invalid={!!error}
          className="min-w-0 flex-1 rounded-xl border border-[#D6E4EA] bg-[#F4F8FA] px-4 py-2.5 text-sm text-[#0B3A4A] placeholder:text-[#5E7D89] disabled:opacity-60"
        />
        <button
          type="button"
          onClick={commit}
          disabled={disabled || full || !draft.trim()}
          className="shrink-0 rounded-xl border border-[#0B3A4A]/30 px-4 text-sm font-semibold text-[#0B3A4A] hover:bg-[#E8F0F3] disabled:opacity-40"
        >
          Ekle
        </button>
      </div>
      <p id={`${id}Hint`} className="mt-1 text-xs text-[#45636F]">
        {hint} ({value.length}/{DETAIL_MAX_ITEMS})
      </p>
      {error && (
        <p id={`${id}Err`} role="alert" className="mt-1 text-xs text-[#B02E25]">
          {error}
        </p>
      )}
    </div>
  );
}
