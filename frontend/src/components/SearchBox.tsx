"use client";

import { Icon } from "./icons";

export function SearchBox({
  query,
  onQuery,
  placeholder = "Ara",
}: {
  query: string;
  onQuery: (q: string) => void;
  placeholder?: string;
}) {
  const handleInput = (val: string) => onQuery((val || "").trim() ? val : "");
  const searching = query.trim() !== "";

  return (
    <div className="flex items-center gap-2.5 rounded-xl border border-[#D6E4EA] bg-[#FFFFFF] px-3.5 py-2.5 transition focus-within:border-[#0B3A4A]">
      <Icon name="search" className="h-5 w-5 shrink-0 text-[#45636F]" />
      <input
        type="search"
        value={query}
        onChange={(e) => handleInput(e.target.value)}
        placeholder={placeholder}
        aria-label={placeholder}
        className="w-full bg-transparent text-[15px] text-[#0B3A4A] placeholder:text-[#45636F] focus:outline-hidden"
      />
      {searching && (
        <button
          type="button"
          onClick={() => onQuery("")}
          className="shrink-0 rounded-md p-1 text-[#45636F] hover:bg-[#E8F0F3] hover:text-[#0B3A4A]"
          aria-label="Aramayı temizle"
        >
          <Icon name="close" className="h-4 w-4" />
        </button>
      )}
    </div>
  );
}
