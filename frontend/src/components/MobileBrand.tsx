"use client";

import { BrandMark } from "./BrandMark";
import { useSecretClick } from "@/hooks/useSecretClick";

/** Telefonda sol şerit yok: logo burada. Yönetici girişi masaüstündeki gibi 3 hızlı tıkla açılır. */
export function MobileBrand({ onTrigger, isAdmin }: { onTrigger: () => void; isAdmin: boolean }) {
  const secret = useSecretClick(onTrigger);
  return (
    <div className="sm:hidden mb-2 flex items-center gap-2 px-0.5">
      <button
        type="button"
        onClick={isAdmin ? onTrigger : secret}
        className="flex items-center gap-2 rounded-xl"
        aria-label="SinopCepte"
      >
        <BrandMark size={32} className="h-8 w-8" />
        <span className="font-display text-base font-black tracking-tight text-[#0B3A4A]">
          Sinop<span className="text-rose-700">Cepte</span>
        </span>
      </button>
    </div>
  );
}
