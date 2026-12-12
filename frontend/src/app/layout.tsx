import type { Metadata } from "next";
import { Bricolage_Grotesque, Onest } from "next/font/google";
import "./globals.css";

const onest = Onest({
  variable: "--font-onest",
  subsets: ["latin", "latin-ext"],
  weight: ["400", "500", "600", "700", "800"],
  display: "swap",
});

const bricolage = Bricolage_Grotesque({
  variable: "--font-bricolage",
  subsets: ["latin", "latin-ext"],
  weight: ["500", "700", "800"],
  display: "swap",
});

export const metadata: Metadata = {
  title: "SinopCepte | Canlı Şehir Rehberi & Dikey Akış Portalı",
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html lang="tr" className={`dark ${onest.variable} ${bricolage.variable}`} suppressHydrationWarning>
      <head>
        <script
          dangerouslySetInnerHTML={{
            __html: `document.documentElement.classList.add('dark');try{localStorage.setItem('sinopcepte_theme','dark');}catch(e){}`,
          }}
        />
      </head>
      <body className="bg-[#0a141b] text-slate-100 font-sans antialiased selection:bg-rose-500 selection:text-slate-950 min-h-screen overflow-x-clip w-full max-w-full">
        {children}
      </body>
    </html>
  );
}
