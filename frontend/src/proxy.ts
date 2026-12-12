import { NextResponse, type NextRequest } from "next/server";

// Oturum çerezi olmayan ziyaretçi içerik sayfalarını açamaz; karşılama ekranına (/) gönderilir.
// Çerezin geçerliliğini backend denetler; bu yalnız ilk süzgeç.
export function proxy(req: NextRequest) {
  if (!req.cookies.get("JSESSIONID")) {
    return NextResponse.redirect(new URL("/", req.url));
  }
  return NextResponse.next();
}

export const config = {
  matcher: ["/mekan/:path*", "/u/:path*", "/profil/:path*", "/aykut-burayi-oku/:path*"],
};
