// Tek çizgi ikon seti (24×24, 1.8 kalınlık, currentColor). Menü ve düğmelerde emoji yerine bunlar kullanılır;
// emoji her cihazda farklı çizildiği için arayüz öğesi olarak kullanılmaz (içerikte kalabilir).

import type { SVGProps } from "react";

export type IconName =
  | "venue"
  | "feed"
  | "okey"
  | "tag"
  | "campus"
  | "bus"
  | "briefcase"
  | "bell"
  | "user"
  | "settings"
  | "logout"
  | "search"
  | "phone"
  | "pin"
  | "chat"
  | "shield"
  | "login"
  | "close"
  | "arrowLeft"
  | "sun"
  | "pill"
  | "calendar";

const PATHS: Record<IconName, string> = {
  venue: "M5 4h14l-7 8zM12 12v7M8 20h8",
  feed: "M4 5h16v11H8l-4 4zM8 9h8M8 12h5",
  okey: "M4 6h7v12H4zM13 6h7v12h-7zM7.5 10v4M16.5 10v4",
  tag: "M3 12V4h8l9 9-8 8zM7.5 7.5h.01",
  campus: "M2 9l10-5 10 5-10 5zM6 11v5c3 2 9 2 12 0v-5",
  bus: "M5 4h14v12H5zM5 11h14M7 19v-3M17 19v-3M8 14h.01M16 14h.01",
  briefcase: "M3 8h18v11H3zM8 8V5h8v3M3 13h18",
  bell: "M6 16V11a6 6 0 0 1 12 0v5l2 2H4zM10 20a2 2 0 0 0 4 0",
  user: "M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM4 21a8 8 0 0 1 16 0",
  settings:
    "M12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6zM19 12l2-1-1-3-2 .2-1.3-1.3.2-2-3-1-1 2h-1.8l-1-2-3 1 .2 2L5.9 8.2 4 8 3 11l2 1v0l-2 1 1 3 2-.2 1.3 1.3-.2 2 3 1 1-2h1.8l1 2 3-1-.2-2 1.3-1.3 2 .2 1-3z",
  logout: "M15 4h4v16h-4M10 8l-4 4 4 4M6 12h10",
  search: "M11 18a7 7 0 1 0 0-14 7 7 0 0 0 0 14zM20 20l-4-4",
  phone: "M5 4h4l2 5-2.5 1.5a11 11 0 0 0 5 5L15 13l5 2v4a2 2 0 0 1-2 2A16 16 0 0 1 3 6a2 2 0 0 1 2-2z",
  pin: "M12 21s-7-6.2-7-11a7 7 0 0 1 14 0c0 4.8-7 11-7 11zM12 12.5a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5z",
  chat: "M20 11.5a8 8 0 0 1-11.7 7.1L4 20l1.4-4.1A8 8 0 1 1 20 11.5z",
  shield: "M12 3l8 3v6c0 4.5-3.4 8.2-8 9-4.6-.8-8-4.5-8-9V6z",
  login: "M9 4H5v16h4M14 8l4 4-4 4M18 12H8",
  close: "M6 6l12 12M18 6L6 18",
  arrowLeft: "M19 12H5M11 6l-6 6 6 6",
  sun: "M12 16a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4",
  pill: "M10.5 3.5a5 5 0 0 1 7 7l-7 7a5 5 0 0 1-7-7zM7 7l7 7",
  calendar: "M4 6h16v14H4zM4 10h16M8 3v4M16 3v4",
};

export function Icon({ name, className = "h-5 w-5", ...rest }: { name: IconName } & SVGProps<SVGSVGElement>) {
  return (
    <svg
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth={1.8}
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      focusable="false"
      className={className}
      {...rest}
    >
      <path d={PATHS[name]} />
    </svg>
  );
}
