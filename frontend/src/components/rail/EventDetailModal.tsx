"use client";

import type { LiveEvent } from "@/lib/types";
import { EventCard } from "../EventCard";
import { Modal } from "../Modal";

/** Etkinlik detayı penceresi (sağ sütun ve telefondaki "Şu an Sinop'ta" satırı açar). */
export function EventDetailModal({ ev, onClose }: { ev: LiveEvent; onClose: () => void }) {
  return (
    <Modal onClose={onClose} className="fixed inset-0 z-50 bg-black/60 flex items-center justify-center p-4" aria-label={ev.title}>
      <div className="relative w-full max-w-md">
        <button
          type="button"
          onClick={onClose}
          className="absolute -top-10 right-0 rounded-lg px-2 py-1 text-sm font-semibold text-[#fff]"
          aria-label="Kapat"
        >
          Kapat
        </button>
        <EventCard ev={ev} />
      </div>
    </Modal>
  );
}
