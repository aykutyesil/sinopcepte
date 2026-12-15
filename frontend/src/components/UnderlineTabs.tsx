"use client";

/** Twitter tarzı eşit genişlikte sekmeler; seçili sekmenin altında kalın çizgi. */
export function UnderlineTabs<K extends string>({
  tabs,
  value,
  onChange,
  label,
}: {
  tabs: readonly { key: K; label: string }[];
  value: K;
  onChange: (k: K) => void;
  label: string;
}) {
  return (
    <div role="tablist" aria-label={label} className="flex border-b border-[#D6E4EA] bg-[#FFFFFF]">
      {tabs.map((t) => {
        const on = t.key === value;
        return (
          <button
            key={t.key}
            type="button"
            role="tab"
            aria-selected={on}
            onClick={() => onChange(t.key)}
            className="flex flex-1 justify-center transition hover:bg-[#F4F8FA] focus-visible:bg-[#E8F0F3] focus-visible:outline-hidden"
          >
            <span className={`relative py-3.5 text-[15px] ${on ? "font-bold text-[#0B3A4A]" : "font-medium text-[#45636F]"}`}>
              {t.label}
              {on && <span className="absolute inset-x-0 bottom-0 h-1 rounded-full bg-[#0B3A4A]" aria-hidden="true" />}
            </span>
          </button>
        );
      })}
    </div>
  );
}
