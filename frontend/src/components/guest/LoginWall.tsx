import Link from "next/link";
import { BrandMark } from "../BrandMark";

/**
 * Giriş yapmamış ziyaretçinin gördüğü tek ekran (Twitter'ın karşılama ekranı gibi): site içeriği
 * gösterilmez, yalnız kayıt ol / giriş yap.
 */
export function LoginWall() {
  return (
    <main className="min-h-screen w-full bg-[#0a141b] text-slate-100 flex flex-col" data-testid="login-wall">
      <div className="flex-1 grid lg:grid-cols-2 items-center max-w-6xl w-full mx-auto px-6 py-10 gap-10">
        <div className="flex lg:justify-center">
          <BrandMark size={320} className="w-16 h-16 lg:w-80 lg:h-80" />
        </div>
        <div className="max-w-md">
          <h1 className="font-display font-extrabold text-5xl sm:text-6xl leading-[1.05] tracking-tight text-white">
            Sinop&apos;ta şu an neler oluyor
          </h1>
          <p className="mt-8 font-display font-bold text-2xl sm:text-3xl text-slate-200">Hemen katıl.</p>
          <div className="mt-6 flex flex-col gap-3 w-full max-w-xs">
            <Link
              href="/kayit"
              className="text-center px-5 py-3 rounded-full bg-rose-500 hover:bg-rose-400 text-slate-950 font-bold transition"
            >
              Hesap oluştur
            </Link>
            <p className="text-[11px] text-slate-500 leading-snug">
              Kayıt olarak{" "}
              <Link href="/kvkk" className="text-cyan-300 hover:underline">
                KVKK aydınlatma metnini
              </Link>{" "}
              kabul etmiş olursun.
            </p>
          </div>
          <div className="mt-10 w-full max-w-xs">
            <p className="font-bold text-slate-100 mb-3">Zaten hesabın var mı?</p>
            <Link
              href="/giris"
              className="block text-center px-5 py-3 rounded-full border border-slate-600 hover:bg-slate-900 text-rose-300 font-bold transition"
            >
              Giriş yap
            </Link>
          </div>
        </div>
      </div>
      <footer className="text-center text-xs text-slate-500 py-4">© {new Date().getFullYear()} SinopCepte</footer>
    </main>
  );
}
