"use client";

export function SearchBox({ query, onQuery }: { query: string; onQuery: (q: string) => void }) {
  const handleInput = (val: string) => onQuery((val || "").trim() ? val : "");
  const searching = query.trim() !== "";

  return (
    <div className="bg-[#12212b] border border-slate-800/80 rounded-xl px-3.5 py-2 flex items-center gap-2.5 focus-within:border-slate-600 transition">
      <svg className="w-4 h-4 text-slate-500 shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z" />
      </svg>
      <input
        type="text"
        value={query}
        onChange={(e) => handleInput(e.target.value)}
        placeholder="Mekan, etkinlik, nöbetçi eczane veya 2. el ara..."
        className="w-full bg-transparent text-sm text-slate-100 placeholder-slate-500 focus:outline-hidden font-normal"
      />
      {searching && (
        <button
          type="button"
          onClick={() => onQuery("")}
          className="text-xs text-slate-400 hover:text-white px-1.5 py-0.5 rounded bg-slate-800 shrink-0"
          aria-label="Aramayı temizle"
        >
          ✕
        </button>
      )}
    </div>
  );
}
