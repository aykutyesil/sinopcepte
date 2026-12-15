import type { Metadata, Viewport } from "next";
import { Bricolage_Grotesque, Onest } from "next/font/google";
import "./globals.css";
import { DialogHost } from "@/components/DialogHost";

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

const TITLE = "SinopCepte | Sinop Şehir Rehberi";
const DESCRIPTION = "Sinop'ta mekanlar, nöbetçi eczane, dolmuş saatleri ve şehirde olan biten tek yerde.";

export const metadata: Metadata = {
  // Paylaşım görselleri için mutlak adres; canlıda SITE_URL ortam değişkeni verilmeli.
  metadataBase: new URL(process.env.SITE_URL || "http://localhost:3000"),
  title: TITLE,
  description: DESCRIPTION,
  openGraph: {
    title: TITLE,
    description: DESCRIPTION,
    siteName: "SinopCepte",
    locale: "tr_TR",
    type: "website",
    images: [{ url: "/icon.png", alt: "SinopCepte" }],
  },
  twitter: { card: "summary", title: TITLE, description: DESCRIPTION, images: ["/icon.png"] },
};

export const viewport: Viewport = {
  themeColor: "#0B3A4A",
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
      <body className="bg-[#F4F8FA] text-slate-100 font-sans antialiased selection:bg-rose-500 selection:text-slate-950 min-h-screen overflow-x-clip w-full max-w-full">
        <a
          href="#icerik"
          className="sr-only focus:not-sr-only focus:fixed focus:left-3 focus:top-3 focus:z-[100] focus:rounded-lg focus:bg-[#0B3A4A] focus:px-4 focus:py-2 focus:text-sm focus:font-bold focus:text-[#fff]"
        >
          İçeriğe geç
        </a>
        {children}
        <DialogHost />
      </body>
    </html>
  );
}
