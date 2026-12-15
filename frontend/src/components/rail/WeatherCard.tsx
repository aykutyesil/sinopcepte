import type { WeatherNow } from "@/lib/weather";
import { weatherIconOf, weatherTemp } from "@/hooks/useWeather";

export function WeatherCard({ weather }: { weather: WeatherNow | null }) {
  return (
    <div className="rounded-xl p-4 bg-[#FFFFFF] border border-slate-800/80 hover:border-slate-700 transition">
      {/* Üst Kısım: Başlık ve Mevcut Hava Durumu */}
      <div className="flex items-center justify-between mb-2 pb-2 border-b border-slate-800/80">
        <span className="text-[11px] tabular-nums font-bold text-cyan-400  ">
          Sinop Hava Durumu
        </span>
        <div className="flex items-center gap-1.5 text-xs text-slate-200 font-medium">
          <span className="text-base">{weatherIconOf(weather)}</span>
          <span>{weather?.condition || "Yükleniyor..."}</span>
        </div>
      </div>

      {/* Ana Sıcaklık Gösterimi */}
      <div className="flex items-baseline justify-between my-2">
        <div className="flex items-baseline gap-1.5">
          <span className="text-3xl font-black text-white tabular-nums tracking-tight">
            {weatherTemp(weather)}
          </span>
        </div>
        <span className="text-xs text-slate-400 font-medium">
          Merkez &amp; Liman
        </span>
      </div>

      {/* 2'li Izgara: Rüzgar Hızı & Nem Miktarı */}
      <div className="grid grid-cols-2 gap-2 mt-3 pt-2.5 border-t border-slate-800/60 text-xs">
        <div className="flex items-center gap-2 p-2 rounded-lg bg-slate-900 border border-slate-800/80">
          <span className="text-sm">💨</span>
          <div>
            <span className="block text-[10px] text-slate-400 tabular-nums">Rüzgar</span>
            <span className="font-bold text-slate-200 tabular-nums">
              {weather ? `${weather.windSpeed} km/s` : "--"}
            </span>
          </div>
        </div>

        <div className="flex items-center gap-2 p-2 rounded-lg bg-slate-900 border border-slate-800/80">
          <span className="text-sm">💧</span>
          <div>
            <span className="block text-[10px] text-slate-400 tabular-nums">Nem</span>
            <span className="font-bold text-slate-200 tabular-nums">
              {weather ? `%${weather.humidity}` : "--"}
            </span>
          </div>
        </div>
      </div>
    </div>
  );
}
