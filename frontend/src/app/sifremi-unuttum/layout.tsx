import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "Şifremi unuttum | SinopCepte",
  description: "SinopCepte hesabının şifresini sıfırlamak için bağlantı iste.",
};

export default function Layout({ children }: { children: React.ReactNode }) {
  return children;
}
