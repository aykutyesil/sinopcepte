"use client";

import { useEffect, useState } from "react";
import {
  fetchBusinessLeads,
  setBusinessLeadStatus,
  type BusinessLead,
  type BusinessLeadStatus,
  type BusinessService,
} from "@/lib/client-api";

const SERVICE_LABEL: Record<BusinessService, string> = {
  sinopcepte: "SinopCepte'de öne çıkma",
  google: "Google Haritalar kaydı",
  paket: "İkisi + aylık bakım",
  diger: "Konuşalım",
};

const STATUS: { value: BusinessLeadStatus; label: string; cls: string }[] = [
  { value: "NEW", label: "Yeni", cls: "bg-amber-500 text-slate-950" },
  { value: "CONTACTED", label: "Arandı", cls: "bg-cyan-600 text-[#fff]" },
  { value: "DONE", label: "Anlaşıldı", cls: "bg-emerald-600 text-[#fff]" },
  { value: "REJECTED", label: "Olmadı", cls: "bg-slate-600 text-[#fff]" },
];

/** "İşletmeler için" sayfasından gelen başvurular. */
export function AdminBusinessTab() {
  const [leads, setLeads] = useState<BusinessLead[] | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState<string | null>(null);

  useEffect(() => {
    fetchBusinessLeads().then(setLeads).catch(() => setError("Başvurular yüklenemedi."));
  }, []);

  const change = async (id: string, status: BusinessLeadStatus) => {
    setBusy(id);
    setError(null);
    try {
      const updated = await setBusinessLeadStatus(id, status);
      setLeads((cur) => cur?.map((l) => (l.id === id ? updated : l)) ?? null);
    } catch {
      setError("Durum değiştirilemedi.");
    } finally {
      setBusy(null);
    }
  };

  if (!leads) return <p className="p-4 text-xs text-slate-400">{error ?? "Yükleniyor..."}</p>;

  return (
    <div className="space-y-3">
      <p className="text-xs text-slate-400">
        /isletmeler sayfasından gelen başvurular. Sayfa &quot;Özellikler&quot; sekmesindeki &quot;İşletmeler için&quot; bayrağıyla açılır.
      </p>
      {error && <p className="text-xs text-rose-400">{error}</p>}
      {leads.length === 0 ? (
        <p className="p-6 text-center text-sm text-slate-400">Henüz başvuru yok.</p>
      ) : (
        <ul className="space-y-2">
          {leads.map((l) => (
            <li key={l.id} className="space-y-2 p-3 rounded-xl bg-slate-900/80 border border-slate-800">
              <div className="flex flex-wrap items-baseline justify-between gap-2">
                <p className="text-sm font-bold text-white">{l.venueName}</p>
                <span className="text-[10px] text-slate-500">{new Date(l.createdAt).toLocaleString("tr-TR")}</span>
              </div>
              <p className="text-xs text-slate-300">
                {l.contactName} ·{" "}
                <a href={`tel:${l.phone.replace(/\s/g, "")}`} className="font-semibold text-cyan-400 hover:underline">
                  {l.phone}
                </a>{" "}
                · {SERVICE_LABEL[l.service] ?? l.service}
                {l.itemId && (
                  <>
                    {" · "}
                    <a href={`/mekan/${l.itemId}`} className="text-slate-400 hover:underline" target="_blank" rel="noreferrer">
                      mekan sayfası
                    </a>
                  </>
                )}
              </p>
              {l.note && <p className="text-xs text-slate-400 whitespace-pre-wrap">{l.note}</p>}
              <div className="flex flex-wrap gap-1.5">
                {STATUS.map((s) => (
                  <button
                    key={s.value}
                    type="button"
                    disabled={busy === l.id || l.status === s.value}
                    onClick={() => change(l.id, s.value)}
                    className={`px-2.5 py-1 rounded-lg text-[11px] font-bold transition ${
                      l.status === s.value ? s.cls : "bg-slate-800 text-slate-400 hover:bg-slate-700"
                    } disabled:cursor-default`}
                  >
                    {s.label}
                  </button>
                ))}
              </div>
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}
