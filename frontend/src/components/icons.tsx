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
  | "heart"
  | "repost"
  | "reply"
  | "shield"
  | "login"
  | "close"
  | "arrowLeft"
  | "sun"
  | "pill"
  | "calendar"
  | "egg"
  | "plate"
  | "cup"
  | "tree"
  | "wave"
  | "castle"
  | "cart"
  | "car"
  | "flower"
  | "taxi";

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
  heart: "M12 20s-7.5-4.6-9.2-9.3C1.7 7.5 3.8 4.5 7 4.5c2 0 3.5 1.2 5 3 1.5-1.8 3-3 5-3 3.2 0 5.3 3 4.2 6.2C19.5 15.4 12 20 12 20z",
  repost: "M7 7h11l-3-3M18 7l-3 3M17 17H6l3 3M6 17l3-3M4 13V9a2 2 0 0 1 2-2M20 11v4a2 2 0 0 1-2 2",
  reply: "M20 11.5a8 8 0 0 1-11.7 7.1L4 20l1.4-4.1A8 8 0 1 1 20 11.5z",
  chat: "M20 11.5a8 8 0 0 1-11.7 7.1L4 20l1.4-4.1A8 8 0 1 1 20 11.5z",
  shield: "M12 3l8 3v6c0 4.5-3.4 8.2-8 9-4.6-.8-8-4.5-8-9V6z",
  login: "M9 4H5v16h4M14 8l4 4-4 4M18 12H8",
  close: "M6 6l12 12M18 6L6 18",
  arrowLeft: "M19 12H5M11 6l-6 6 6 6",
  sun: "M12 16a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4",
  pill: "M10.5 3.5a5 5 0 0 1 7 7l-7 7a5 5 0 0 1-7-7zM7 7l7 7",
  calendar: "M4 6h16v14H4zM4 10h16M8 3v4M16 3v4",
  egg: "M12 3c3.5 0 6 5.5 6 10a6 6 0 0 1-12 0c0-4.5 2.5-10 6-10z",
  plate: "M12 18a6 6 0 1 0 0-12 6 6 0 0 0 0 12zM3 4v6a2 2 0 0 0 2 2v8M21 4c-1.5 0-2 2-2 5h2v11",
  cup: "M4 8h13v5a6 6 0 0 1-12 0zM17 9h1.5a2.5 2.5 0 0 1 0 5H17M8 3v2M12 3v2",
  tree: "M12 3l6 9h-3l4 5H5l4-5H6zM12 17v4",
  wave: "M2 15c2.5 0 2.5-2 5-2s2.5 2 5 2 2.5-2 5-2 2.5 2 5 2M2 19c2.5 0 2.5-2 5-2s2.5 2 5 2 2.5-2 5-2 2.5 2 5 2M15 4l-5 7M14 4h5",
  castle: "M4 21V9h3V6h3v3h4V6h3v3h3v12zM10 21v-5h4v5",
  cart: "M3 4h2l2.5 11h11L21 7H6.5M9 20h.01M18 20h.01",
  car: "M5 16h14v-4l-2-5H7l-2 5zM5 12h14M7 19v-3M17 19v-3M8 14.5h.01M16 14.5h.01",
  taxi: "M5 16h14v-4l-2-5H7l-2 5zM5 12h14M7 19v-3M17 19v-3M10 4h4v3h-4z",
  flower: "M12 13a3 3 0 1 0 0-6 3 3 0 0 0 0 6zM12 7a3 3 0 0 1 3-3M12 13v8M12 17c-2 0-4-1-5-3M9 7a3 3 0 0 0-3-3",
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
