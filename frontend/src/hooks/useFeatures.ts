"use client";

import { useSyncExternalStore } from "react";
import { fetchFeatures, type FeatureFlags } from "@/lib/features";

// Tek bir paylaşılan kopya: sayfadaki tüm bileşenler aynı isteği kullanır.
let flags: FeatureFlags = {};
let loaded = false;
let inflight: Promise<void> | null = null;
const listeners = new Set<() => void>();
const EMPTY: FeatureFlags = {};

function emit() {
  listeners.forEach((l) => l());
}

export function refreshFeatures(): Promise<void> {
  inflight = fetchFeatures()
    .then((f) => {
      flags = f;
      loaded = true;
      emit();
    })
    .catch(() => {
      loaded = true;
      emit();
    })
    .finally(() => {
      inflight = null;
    });
  return inflight;
}

function subscribe(l: () => void) {
  listeners.add(l);
  if (!loaded && !inflight) void refreshFeatures();
  return () => listeners.delete(l);
}

/** Açık özellikler. Yüklenene kadar hepsi kapalı görünür. */
export function useFeatures(): FeatureFlags {
  return useSyncExternalStore(subscribe, () => flags, () => EMPTY);
}
