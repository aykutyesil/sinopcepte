"use client";

import { useEffect, useRef, useState } from "react";
import { onDialogRequest, type DialogRequest } from "@/lib/dialog";

/** askConfirm/showAlert pencerelerini gösterir. Kökte bir kez durur. Esc vazgeçer, Enter onaylar. */
export function DialogHost() {
  const [queue, setQueue] = useState<DialogRequest[]>([]);
  const okRef = useRef<HTMLButtonElement>(null);
  const current = queue[0];

  const close = (ok: boolean) => {
    if (!current) return;
    current.resolve(current.kind === "alert" ? true : ok);
    setQueue((q) => q.slice(1));
  };

  useEffect(() => {
    onDialogRequest((r) => setQueue((q) => [...q, r]));
    return () => onDialogRequest(null);
  }, []);

  useEffect(() => {
    if (!current) return;
    const prev = document.activeElement as HTMLElement | null;
    okRef.current?.focus();
    const onKey = (e: KeyboardEvent) => {
      if (e.key === "Escape") {
        e.preventDefault();
        close(false);
      }
    };
    window.addEventListener("keydown", onKey);
    return () => {
      window.removeEventListener("keydown", onKey);
      prev?.focus?.();
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [current?.id]);

  if (!current) return null;
  const titleId = `dlg-title-${current.id}`;
  const msgId = `dlg-msg-${current.id}`;
  return (
    <div className="fixed inset-0 z-[200] flex items-center justify-center bg-[#0B3A4A]/40 p-4 backdrop-blur-[2px] dlg-fade" onMouseDown={() => close(false)}>
      <div
        role={current.kind === "confirm" ? "alertdialog" : "dialog"}
        aria-modal="true"
        aria-labelledby={current.title ? titleId : undefined}
        aria-describedby={msgId}
        className="dlg-pop w-full max-w-sm rounded-2xl border border-[#D6E4EA] bg-[#FFFFFF] p-5 shadow-[0_12px_40px_rgba(11,58,74,0.18)]"
        onMouseDown={(e) => e.stopPropagation()}
      >
        {current.title && (
          <h2 id={titleId} className="mb-1 font-display text-lg font-bold text-[#0B3A4A]">
            {current.title}
          </h2>
        )}
        <p id={msgId} className="text-[15px] leading-relaxed text-[#0B3A4A]">
          {current.message}
        </p>
        <div className="mt-5 flex justify-end gap-2">
          {current.kind === "confirm" && (
            <button
              type="button"
              onClick={() => close(false)}
              className="rounded-full border border-[#D6E4EA] bg-[#FFFFFF] px-4 py-2 text-sm font-semibold text-[#0B3A4A] transition hover:bg-[#F4F8FA]"
            >
              {current.cancelLabel}
            </button>
          )}
          <button
            ref={okRef}
            type="button"
            onClick={() => close(true)}
            className={`rounded-full px-4 py-2 text-sm font-bold text-[#fff] transition focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#0B3A4A] ${
              current.danger ? "bg-[#B02E25] hover:bg-[#962620]" : "bg-[#0B3A4A] hover:bg-[#0E4A5E]"
            }`}
          >
            {current.confirmLabel}
          </button>
        </div>
      </div>
    </div>
  );
}
