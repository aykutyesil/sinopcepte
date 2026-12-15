"use client";

import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import {
  CATEGORY_INFO,
  getLobbies,
  type Lobby,
  type LobbyCategory,
} from "@/lib/okeye4";
import type { AuthUser } from "@/lib/types";
import { LobbyCard } from "./LobbyCard";
import { CreateLobbyModal } from "./CreateLobbyModal";
import { ApplyModal } from "./ApplyModal";
import { HostManageModal } from "./HostManageModal";
import { TabIntro } from "../ui";

export function Okeye4Feed({ me }: { me?: AuthUser | null }) {
  const router = useRouter();
  const [lobbies, setLobbies] = useState<Lobby[]>([]);
  const [activeCategory, setActiveCategory] = useState<LobbyCategory | "all">("all");
  const [createOpen, setCreateOpen] = useState(false);
  const [selectedApplyLobby, setSelectedApplyLobby] = useState<Lobby | null>(null);
  const [selectedManageLobby, setSelectedManageLobby] = useState<Lobby | null>(null);

  const refresh = () => {
    setLobbies(getLobbies());
  };

  useEffect(() => {
    const timer = setTimeout(() => {
      refresh();
    }, 0);
    return () => clearTimeout(timer);
  }, []);

  const isLoggedIn = Boolean(me && (me.handle || me.username));

  const handleOpenCreate = () => {
    if (!isLoggedIn) {
      router.push("/giris");
      return;
    }
    setCreateOpen(true);
  };

  const handleApply = (lobby: Lobby) => {
    if (!isLoggedIn) {
      router.push("/giris");
      return;
    }
    setSelectedApplyLobby(lobby);
  };

  const filtered = lobbies.filter((l) => {
    if (activeCategory === "all") return true;
    return l.category === activeCategory;
  });


  return (
    <div className="space-y-4">
      {/* Üst Banner & CTA */}
      <TabIntro
        text="Sinop'taki okey ve tavla masalarında eksik oyuncu bul ya da kendi masanı kur."
        action="Masa aç"
        onAction={handleOpenCreate}
      />

      {/* Kategori Filtre Çipleri */}
      <div className="flex items-center gap-1.5 overflow-x-auto pb-1 no-scrollbar">
        <button
          type="button"
          onClick={() => setActiveCategory("all")}
          className={`px-3 py-1.5 rounded-xl text-xs font-bold transition whitespace-nowrap ${
            activeCategory === "all"
              ? "text-[#fff] bg-[#0B3A4A] text-[#fff] border border-[#0B3A4A] font-semibold"
              : "bg-[#FFFFFF] text-[#45636F] border border-[#D6E4EA] hover:text-[#0B3A4A] hover:border-[#0B3A4A]/40"
          }`}
        >
           Tümü ({lobbies.length})
        </button>

        {(Object.keys(CATEGORY_INFO) as LobbyCategory[]).map((cat) => {
          const info = CATEGORY_INFO[cat];
          const isSelected = activeCategory === cat;
          const count = lobbies.filter((l) => l.category === cat).length;
          return (
            <button
              key={cat}
              type="button"
              onClick={() => setActiveCategory(cat)}
              className={`px-3 py-1.5 rounded-xl text-xs font-bold transition whitespace-nowrap flex items-center gap-1.5 ${
                isSelected
                  ? "text-[#fff] bg-[#0B3A4A] text-[#fff] border border-[#0B3A4A] font-semibold"
                  : "bg-[#FFFFFF] text-[#45636F] border border-[#D6E4EA] hover:text-[#0B3A4A] hover:border-[#0B3A4A]/40"
              }`}
            >
              <span>{info.label}</span>
              <span className="text-xs tabular-nums opacity-70">({count})</span>
            </button>
          );
        })}
      </div>

      {/* İlan Akışı */}
      <div className="space-y-4">
        {filtered.length === 0 ? (
          <div className="p-12 text-center bg-[#F4F8FA] rounded-3xl border border-slate-800 text-slate-400 text-xs">
            Bu kategoride şu an açık masa bulunmuyor.
            <div className="mt-3">
              <button
                type="button"
                onClick={handleOpenCreate}
                className="px-4 py-2 rounded-xl hover: text-[#fff] font-bold transition text-xs bg-[#0B3A4A] hover:bg-[#0E4A5E] text-[#fff]"
              >
                İlk İlanı Sen Aç →
              </button>
            </div>
          </div>
        ) : (
          filtered.map((lobby) => (
            <LobbyCard
              key={lobby.id}
              lobby={lobby}
              currentUser={me}
              onApply={handleApply}
              onManage={(l) => setSelectedManageLobby(l)}
            />
          ))
        )}
      </div>

      {/* Modallar */}
      <CreateLobbyModal
        isOpen={createOpen}
        onClose={() => setCreateOpen(false)}
        onCreated={() => {
          refresh();
        }}
        currentUser={me}
      />

      <ApplyModal
        lobby={selectedApplyLobby}
        isOpen={Boolean(selectedApplyLobby)}
        onClose={() => setSelectedApplyLobby(null)}
        onApplied={() => {
          refresh();
        }}
        currentUser={me}
      />

      <HostManageModal
        lobby={selectedManageLobby}
        isOpen={Boolean(selectedManageLobby)}
        onClose={() => setSelectedManageLobby(null)}
        onUpdated={() => {
          refresh();
          if (selectedManageLobby) {
            const current = getLobbies().find((l) => l.id === selectedManageLobby.id);
            setSelectedManageLobby(current || null);
          }
        }}
      />
    </div>
  );
}
