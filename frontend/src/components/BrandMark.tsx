import Image from "next/image";

// SinopCepte logo simgesi (gün batımında Sinop Kalesi + konum iğnesi).
// Kaynak: Reklamlar/public/sinopcepte/brand/icon.png → public/brand/icon.png (256 px, dış zemin şeffaf).
// Yanındaki "SinopCepte" yazısı HTML olarak kalır (net ve erişilebilir).
export function BrandMark({ size = 40, className = "" }: { size?: number; className?: string }) {
  return (
    <Image
      src="/brand/icon.png"
      alt="SinopCepte"
      width={size}
      height={size}
      unoptimized
      priority
      className={`shrink-0 select-none ${className}`}
      draggable={false}
    />
  );
}
