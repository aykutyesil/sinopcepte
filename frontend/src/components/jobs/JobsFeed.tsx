"use client";

import { useCallback, useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import type { AuthUser } from "@/lib/types";
import {
  JOB_CATEGORIES,
  JOB_KINDS,
  closeJob,
  createJob,
  fetchJobs,
  timeAgo,
  waNumber,
  type JobCategory,
  type JobKind,
  type JobListing,
} from "@/lib/jobs";

import { Modal } from "@/components/Modal";
const KIND_ORDER: JobKind[] = ["ariyorum", "hizmet", "is_ilani"];
const CATEGORY_KEYS = Object.keys(JOB_CATEGORIES) as JobCategory[];

export function JobsFeed({ me }: { me?: AuthUser | null }) {
  const router = useRouter();
  const isLoggedIn = Boolean(me && (me.handle || me.username));
  const [kind, setKind] = useState<JobKind>("ariyorum");
  const [category, setCategory] = useState<JobCategory | "all">("all");
  const [jobs, setJobs] = useState<JobListing[]>([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [formOpen, setFormOpen] = useState(false);

  const load = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      setJobs(await fetchJobs({ kind, category: category === "all" ? undefined : category }));
    } catch (e) {
      setError(e instanceof Error ? e.message : "İlanlar alınamadı.");
    } finally {
      setLoading(false);
    }
  }, [kind, category]);

  useEffect(() => {
    const t = setTimeout(load, 0);
    return () => clearTimeout(t);
  }, [load]);

  const openForm = () => {
    if (!isLoggedIn) {
      router.push("/giris");
      return;
    }
    setFormOpen(true);
  };

  const info = JOB_KINDS[kind];

  return (
    <div className="space-y-4">
      {/* Başlık */}
      <div className="rounded-2xl p-4 sm:p-5 bg-[#FFFFFF] border border-slate-800">
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
          <div>
            <h2 className="text-base sm:text-lg font-bold text-white">İş İlanları & Usta Bul</h2>
            <p className="text-xs text-slate-400 mt-0.5">
              Tesisatçı, elektrikçi, temizlikçi mi arıyorsun? Ustaysan numaranı bırak. Eleman arayan işletmeler de burada.
            </p>
          </div>
          <button
            type="button"
            onClick={openForm}
            className="px-4 py-2 rounded-xl bg-rose-600 hover:bg-rose-500 text-[#fff] font-bold text-xs sm:text-sm transition shrink-0"
          >
            + İlan Ver
          </button>
        </div>

        {/* Tür sekmeleri */}
        <div className="grid grid-cols-3 gap-1 mt-4 p-1 rounded-xl bg-[#F4F8FA] border border-slate-800">
          {KIND_ORDER.map((k) => (
            <button
              key={k}
              type="button"
              onClick={() => setKind(k)}
              className={`py-2 px-1 rounded-lg text-[11px] sm:text-xs font-bold transition ${
                kind === k ? "bg-slate-800 text-white" : "text-slate-400 hover:text-white"
              }`}
            >
              <span className="mr-1">{JOB_KINDS[k].icon}</span>
              {JOB_KINDS[k].label}
            </button>
          ))}
        </div>
        <p className="text-[11px] text-slate-500 mt-2">{info.hint}</p>
      </div>

      {/* Kategori hapları */}
      <div className="flex items-center gap-1.5 overflow-x-auto pb-1 scrollbar-none">
        <Chip on={category === "all"} onClick={() => setCategory("all")}>Tümü</Chip>
        {CATEGORY_KEYS.map((c) => (
          <Chip key={c} on={category === c} onClick={() => setCategory(c)}>
            {JOB_CATEGORIES[c].icon} {JOB_CATEGORIES[c].label}
          </Chip>
        ))}
      </div>

      {/* Liste */}
      {error ? (
        <div className="p-4 rounded-xl bg-rose-500/10 border border-rose-500/30 text-rose-300 text-xs">{error}</div>
      ) : loading && jobs.length === 0 ? (
        <div className="p-8 text-center text-slate-400 text-xs">İlanlar yükleniyor...</div>
      ) : jobs.length === 0 ? (
        <div className="p-8 rounded-2xl bg-[#FFFFFF] border border-slate-800 text-center space-y-3">
          <div className="text-3xl">{info.icon}</div>
          <p className="text-sm text-white font-bold">Bu bölümde henüz ilan yok</p>
          <button
            type="button"
            onClick={openForm}
            className="px-4 py-2 rounded-xl bg-slate-800 hover:bg-slate-700 text-white text-xs font-bold transition"
          >
            İlk ilanı sen ver
          </button>
        </div>
      ) : (
        <div className="space-y-3">
          {jobs.map((j) => (
            <JobCard
              key={j.id}
              job={j}
              onClosed={(id) => setJobs((prev) => prev.filter((x) => x.id !== id))}
            />
          ))}
        </div>
      )}

      {formOpen && (
        <CreateJobModal
          defaultKind={kind}
          onClose={() => setFormOpen(false)}
          onCreated={(j) => {
            setFormOpen(false);
            if (j.kind === kind) setJobs((prev) => [j, ...prev]);
            else setKind(j.kind);
          }}
        />
      )}
    </div>
  );
}

function Chip({ on, onClick, children }: { on: boolean; onClick: () => void; children: React.ReactNode }) {
  return (
    <button
      type="button"
      onClick={onClick}
      className={`px-3 py-1.5 rounded-xl text-xs font-bold whitespace-nowrap border transition ${
        on ? "bg-rose-600 text-[#fff] border-rose-500" : "bg-[#FFFFFF] text-slate-400 hover:text-white border-slate-800"
      }`}
    >
      {children}
    </button>
  );
}

function JobCard({ job, onClosed }: { job: JobListing; onClosed: (id: string) => void }) {
  const cat = JOB_CATEGORIES[job.category] ?? JOB_CATEGORIES.diger;
  const wa = waNumber(job.contactPhone);
  const [busy, setBusy] = useState(false);

  const close = async () => {
    setBusy(true);
    try {
      await closeJob(job.id);
      onClosed(job.id);
    } catch {
      setBusy(false);
    }
  };

  return (
    <article className="p-4 rounded-2xl bg-[#FFFFFF] border border-slate-800 space-y-2.5">
      <div className="flex items-center gap-2 text-[11px] text-slate-400 flex-wrap">
        <span className="px-2 py-0.5 rounded-full bg-slate-800 text-slate-200 font-bold">
          {cat.icon} {cat.label}
        </span>
        <span>{JOB_KINDS[job.kind]?.short}</span>
        <span>•</span>
        <span>📍 {job.location}</span>
        <span className="ml-auto">{timeAgo(job.createdAt)}</span>
      </div>
      <h3 className="text-sm sm:text-base font-bold text-white leading-snug">{job.title}</h3>
      {job.description && <p className="text-xs text-slate-300 whitespace-pre-line">{job.description}</p>}
      <div className="flex items-center justify-between gap-2 flex-wrap pt-1">
        <div className="text-[11px] text-slate-500">
          @{job.authorHandle}
          {job.budget && <span className="ml-2 text-emerald-400 font-bold">{job.budget}</span>}
        </div>
        <div className="flex items-center gap-2">
          {job.mine && (
            <button
              type="button"
              onClick={close}
              disabled={busy}
              className="px-3 py-1.5 rounded-lg border border-slate-700 text-slate-300 hover:text-white text-xs font-bold transition disabled:opacity-50"
            >
              {busy ? "..." : "İlanı Kapat"}
            </button>
          )}
          {job.contactPhone && (
            <a
              href={`tel:${job.contactPhone}`}
              className="px-3 py-1.5 rounded-lg bg-slate-800 hover:bg-slate-700 text-white text-xs font-bold transition"
            >
              📞 {job.contactPhone}
            </a>
          )}
          {wa && (
            <a
              href={`https://wa.me/${wa}`}
              target="_blank"
              rel="noopener noreferrer"
              className="px-3 py-1.5 rounded-lg bg-emerald-600 hover:bg-emerald-500 text-[#fff] text-xs font-bold transition"
            >
              WhatsApp
            </a>
          )}
        </div>
      </div>
    </article>
  );
}

const FIELD =
  "w-full bg-[#F4F8FA] border border-slate-800 focus:border-slate-600 rounded-xl px-3 py-2 text-white text-sm placeholder-slate-600 focus:outline-hidden";

function CreateJobModal({
  defaultKind,
  onClose,
  onCreated,
}: {
  defaultKind: JobKind;
  onClose: () => void;
  onCreated: (j: JobListing) => void;
}) {
  const [kind, setKind] = useState<JobKind>(defaultKind);
  const [category, setCategory] = useState<JobCategory>("tesisat");
  const [title, setTitle] = useState("");
  const [description, setDescription] = useState("");
  const [location, setLocation] = useState("");
  const [budget, setBudget] = useState("");
  const [phone, setPhone] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const phoneRequired = true;
  const budgetLabel = kind === "is_ilani" ? "Ücret (isteğe bağlı)" : kind === "hizmet" ? "Fiyat bilgisi (isteğe bağlı)" : "Bütçe (isteğe bağlı)";

  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (title.trim().length < 5) {
      setError("Başlık en az 5 karakter olmalı.");
      return;
    }
    if (phoneRequired && !phone.trim()) {
      setError("Sana ulaşılabilmesi için numaranı yazmalısın.");
      return;
    }
    setBusy(true);
    setError(null);
    try {
      onCreated(
        await createJob({
          kind,
          category,
          title: title.trim(),
          description: description.trim() || undefined,
          location: location.trim() || undefined,
          budget: budget.trim() || undefined,
          contactPhone: phone.trim() || undefined,
        }),
      );
    } catch (err) {
      setError(err instanceof Error ? err.message : "İlan yayınlanamadı.");
      setBusy(false);
    }
  };

  return (
    <Modal onClose={onClose} className="fixed inset-0 z-50 bg-black/80 flex items-center justify-center p-3 overflow-y-auto">
      <form
        onSubmit={submit}
        className="bg-[#F4F8FA] border border-slate-800 rounded-2xl max-w-lg w-full p-5 space-y-3.5 max-h-[95vh] overflow-y-auto"
      >
        <div className="flex items-center justify-between">
          <h3 className="font-bold text-white text-base">Yeni İlan</h3>
          <button type="button" onClick={onClose} className="text-slate-400 hover:text-white text-lg" aria-label="Kapat">
            ✕
          </button>
        </div>

        <div className="grid grid-cols-3 gap-1 p-1 rounded-xl bg-[#F4F8FA] border border-slate-800">
          {KIND_ORDER.map((k) => (
            <button
              key={k}
              type="button"
              onClick={() => setKind(k)}
              className={`py-2 rounded-lg text-[11px] font-bold transition ${
                kind === k ? "bg-slate-800 text-white" : "text-slate-400 hover:text-white"
              }`}
            >
              {JOB_KINDS[k].icon} {JOB_KINDS[k].label}
            </button>
          ))}
        </div>

        {error && <p className="p-2.5 rounded-xl bg-rose-500/10 border border-rose-500/30 text-rose-300 text-xs font-bold">{error}</p>}

        <label className="block space-y-1 text-xs text-slate-400 font-bold">
          <span>Kategori</span>
          <select value={category} onChange={(e) => setCategory(e.target.value as JobCategory)} className={FIELD}>
            {CATEGORY_KEYS.map((c) => (
              <option key={c} value={c}>
                {JOB_CATEGORIES[c].icon} {JOB_CATEGORIES[c].label}
              </option>
            ))}
          </select>
        </label>

        <label className="block space-y-1 text-xs text-slate-400 font-bold">
          <span>Başlık</span>
          <input value={title} onChange={(e) => setTitle(e.target.value)} maxLength={150} placeholder={JOB_KINDS[kind].titlePlaceholder} className={FIELD} />
        </label>

        <label className="block space-y-1 text-xs text-slate-400 font-bold">
          <span>Açıklama (isteğe bağlı)</span>
          <textarea value={description} onChange={(e) => setDescription(e.target.value)} maxLength={1000} rows={3} className={`${FIELD} resize-none`} />
        </label>

        <div className="grid grid-cols-2 gap-2.5">
          <label className="block space-y-1 text-xs text-slate-400 font-bold">
            <span>Semt</span>
            <input value={location} onChange={(e) => setLocation(e.target.value)} maxLength={120} placeholder="Sinop Merkez" className={FIELD} />
          </label>
          <label className="block space-y-1 text-xs text-slate-400 font-bold">
            <span>{budgetLabel}</span>
            <input value={budget} onChange={(e) => setBudget(e.target.value)} maxLength={60} placeholder="Örn: 500 TL" className={FIELD} />
          </label>
        </div>

        <label className="block space-y-1 text-xs text-slate-400 font-bold">
          <span>Telefon (zorunlu)</span>
          <input value={phone} onChange={(e) => setPhone(e.target.value)} inputMode="tel" placeholder="0532 123 45 67" className={FIELD} />
          <span className="block font-normal text-[11px] text-slate-500">Numaran ilanda herkese görünür.</span>
        </label>

        <div className="flex justify-end gap-2 pt-1">
          <button type="button" onClick={onClose} disabled={busy} className="px-4 py-2 rounded-xl bg-slate-900 text-slate-300 text-xs font-bold">
            Vazgeç
          </button>
          <button type="submit" disabled={busy} className="px-5 py-2 rounded-xl bg-rose-600 hover:bg-rose-500 disabled:opacity-50 text-[#fff] text-xs font-bold">
            {busy ? "Yayınlanıyor..." : "İlanı Yayınla"}
          </button>
        </div>
      </form>
    </Modal>
  );
}
