"use client";

import { useEffect, useRef, type ReactNode } from "react";

// Bütün pencerelerin ortak kabuğu: karartma + erişilebilirlik davranışları.
// - Esc ve karartmaya tıklama onClose() çağırır (iç içe pencerede yalnız en üstteki kapanır).
// - Açılınca odak pencereye (önce "Kapat" düğmesi), kapanınca açan öğeye döner; Tab içeride döner.
// - Açıkken arka sayfa kaymaz.
// - role="dialog", aria-modal ve ilk başlığa bağlı aria-labelledby otomatik verilir.

const stack: symbol[] = [];
let lockCount = 0;
let savedOverflow = "";

const FOCUSABLE =
  'a[href], button:not([disabled]), input:not([disabled]):not([type="hidden"]), select:not([disabled]), textarea:not([disabled]), [tabindex]:not([tabindex="-1"])';

let idSeq = 0;

export function Modal({
  onClose,
  className,
  children,
  "aria-label": ariaLabel,
}: {
  onClose: () => void;
  /** Karartma katmanının sınıfları (konum, renk, hizalama). */
  className: string;
  children: ReactNode;
  "aria-label"?: string;
}) {
  const ref = useRef<HTMLDivElement>(null);
  const closeRef = useRef(onClose);
  const downOnBackdrop = useRef(false);

  useEffect(() => {
    closeRef.current = onClose;
  });

  useEffect(() => {
    const el = ref.current;
    if (!el) return;
    const me = Symbol("modal");
    stack.push(me);
    const opener = document.activeElement instanceof HTMLElement ? document.activeElement : null;

    if (!ariaLabel) {
      const heading = el.querySelector<HTMLElement>("h1, h2, h3, h4, [data-modal-title]");
      if (heading) {
        if (!heading.id) heading.id = `modal-title-${++idSeq}`;
        el.setAttribute("aria-labelledby", heading.id);
      }
    }

    // İlk odak: kapat düğmesi, yoksa ilk odaklanabilir öğe, yoksa pencerenin kendisi.
    const focusables = () => [...el.querySelectorAll<HTMLElement>(FOCUSABLE)].filter((n) => n.offsetParent !== null || n === document.activeElement);
    const closeBtn = [...el.querySelectorAll<HTMLElement>("button")].find((b) => {
      const label = (b.getAttribute("aria-label") ?? b.textContent ?? "").toLowerCase();
      return label.includes("kapat") || label.trim() === "✕" || label.trim() === "×";
    });
    (closeBtn ?? focusables()[0] ?? el).focus({ preventScroll: true });

    if (lockCount++ === 0) {
      savedOverflow = document.body.style.overflow;
      document.body.style.overflow = "hidden";
    }

    const onKey = (e: KeyboardEvent) => {
      if (stack[stack.length - 1] !== me) return;
      if (e.key === "Escape") {
        e.preventDefault();
        closeRef.current();
        return;
      }
      if (e.key !== "Tab") return;
      const list = focusables();
      if (list.length === 0) {
        e.preventDefault();
        el.focus();
        return;
      }
      const first = list[0];
      const last = list[list.length - 1];
      const active = document.activeElement;
      if (e.shiftKey && (active === first || !el.contains(active))) {
        e.preventDefault();
        last.focus();
      } else if (!e.shiftKey && (active === last || !el.contains(active))) {
        e.preventDefault();
        first.focus();
      }
    };
    document.addEventListener("keydown", onKey);

    return () => {
      document.removeEventListener("keydown", onKey);
      const i = stack.indexOf(me);
      if (i >= 0) stack.splice(i, 1);
      if (--lockCount === 0) document.body.style.overflow = savedOverflow;
      if (opener && opener.isConnected) opener.focus({ preventScroll: true });
    };
  }, [ariaLabel]);

  return (
    <div
      ref={ref}
      role="dialog"
      aria-modal="true"
      aria-label={ariaLabel}
      tabIndex={-1}
      className={`${className} outline-none`}
      // Yalnız karartmanın kendisine basılıp bırakılınca kapanır (içeriden sürükleyip dışarı bırakmak kapatmaz).
      onMouseDown={(e) => {
        downOnBackdrop.current = e.target === e.currentTarget;
      }}
      onClick={(e) => {
        if (downOnBackdrop.current && e.target === e.currentTarget) closeRef.current();
        downOnBackdrop.current = false;
      }}
    >
      {children}
    </div>
  );
}
