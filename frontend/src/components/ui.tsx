import type { ReactNode } from "react";

/** Sitenin tek buton/çip dili. Ana eylem lacivert dolu, ikincil çerçeveli, üçüncül düz bağlantı. */
export const BTN_PRIMARY =
  "inline-flex items-center justify-center gap-1.5 rounded-xl bg-[#0B3A4A] px-4 py-2.5 text-sm font-semibold text-[#fff] transition hover:bg-[#0E4A5E] disabled:cursor-not-allowed disabled:bg-[#D6E4EA] disabled:text-[#45636F]";
export const BTN_SECONDARY =
  "inline-flex items-center justify-center gap-1.5 rounded-xl border border-[#0B3A4A]/30 bg-[#FFFFFF] px-4 py-2.5 text-sm font-semibold text-[#0B3A4A] transition hover:bg-[#E8F0F3]";
export const CHIP_ON = "shrink-0 whitespace-nowrap rounded-full bg-[#0B3A4A] px-3.5 py-1.5 text-sm font-semibold text-[#fff]";
export const CHIP_OFF =
  "shrink-0 whitespace-nowrap rounded-full border border-[#D6E4EA] bg-[#FFFFFF] px-3.5 py-1.5 text-sm text-[#45636F] transition hover:border-[#0B3A4A]/40 hover:text-[#0B3A4A]";

export function Chip({ on, onClick, children }: { on: boolean; onClick: () => void; children: ReactNode }) {
  return (
    <button type="button" aria-pressed={on} onClick={onClick} className={on ? CHIP_ON : CHIP_OFF}>
      {children}
    </button>
  );
}

/** Sekmenin başındaki kısa tanıtım: ne işe yarar + tek ana eylem. */
export function TabIntro({
  text,
  action,
  onAction,
  children,
}: {
  text: string;
  action?: string;
  onAction?: () => void;
  children?: ReactNode;
}) {
  return (
    <section className="rounded-2xl border border-[#D6E4EA] bg-[#FFFFFF] p-4 sm:p-5">
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <p className="max-w-xl text-sm leading-relaxed text-[#45636F]">{text}</p>
        {action && onAction && (
          <button type="button" onClick={onAction} className={`${BTN_PRIMARY} shrink-0 self-start sm:self-auto`}>
            {action}
          </button>
        )}
      </div>
      {children}
    </section>
  );
}

/** Liste yüklenirken metin yerine kart iskeleti. */
export function ListSkeleton({ rows = 3 }: { rows?: number }) {
  return (
    <div className="space-y-3" role="status" aria-label="Yükleniyor">
      {Array.from({ length: rows }, (_, i) => (
        <div key={i} className="h-24 animate-pulse rounded-2xl bg-[#E3ECF0]" />
      ))}
    </div>
  );
}
