"use client";

import { useEffect, useState } from "react";
import { fetchAdminFeatures, setFeatureFlag, type AdminFeatureFlag } from "@/lib/client-api";
import { FEATURE_LABELS, type FeatureKey } from "@/lib/features";
import { refreshFeatures } from "@/hooks/useFeatures";

/** Kademeli açılış: her özellik için aç/kapa. Kapalı özellik silinmez, sadece gizlenir (API 404). */
export function AdminFeaturesTab() {
  const [flags, setFlags] = useState<AdminFeatureFlag[] | null>(null);
  const [busyKey, setBusyKey] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    fetchAdminFeatures().then(setFlags).catch(() => setError("Özellikler yüklenemedi."));
  }, []);

  const toggle = async (f: AdminFeatureFlag) => {
    setBusyKey(f.key);
    setError(null);
    try {
      const updated = await setFeatureFlag(f.key, !f.enabled);
      setFlags((cur) => cur?.map((x) => (x.key === updated.key ? updated : x)) ?? null);
      await refreshFeatures();
    } catch {
      setError("Değiştirilemedi, tekrar dene.");
    } finally {
      setBusyKey(null);
    }
  };

  if (!flags) {
    return <p className="p-4 text-xs text-slate-400">{error ?? "Yükleniyor..."}</p>;
  }

  return (
    <div className="space-y-3">
      <p className="text-xs text-slate-400">
        Kapalı özellikler sitede ve mobilde gizlenir, API&apos;leri 404 döner. Veri silinmez; açınca her şey geri gelir.
      </p>
      {error && <p className="text-xs text-rose-400">{error}</p>}
      <ul className="space-y-2">
        {flags.map((f) => (
          <li
            key={f.key}
            className="flex items-center justify-between gap-3 p-3 rounded-xl bg-slate-900/80 border border-slate-800"
          >
            <div className="min-w-0">
              <p className="text-sm font-bold text-white truncate">{FEATURE_LABELS[f.key as FeatureKey] ?? f.key}</p>
              <p className="text-[10px] tabular-nums text-slate-500 truncate">
                {f.updatedBy ? `@${f.updatedBy} · ${new Date(f.updatedAt).toLocaleString("tr-TR")}` : "hiç değiştirilmedi"}
              </p>
            </div>
            <button
              type="button"
              role="switch"
              aria-checked={f.enabled}
              aria-label={`${FEATURE_LABELS[f.key as FeatureKey] ?? f.key} ${f.enabled ? "kapat" : "aç"}`}
              disabled={busyKey === f.key}
              onClick={() => toggle(f)}
              className={`shrink-0 px-3 py-1.5 rounded-lg text-xs font-bold transition disabled:opacity-50 ${
                f.enabled ? "bg-emerald-600 hover:bg-emerald-500 text-[#fff]" : "bg-slate-800 hover:bg-slate-700 text-slate-300"
              }`}
            >
              {f.enabled ? "Açık" : "Kapalı"}
            </button>
          </li>
        ))}
      </ul>
    </div>
  );
}
