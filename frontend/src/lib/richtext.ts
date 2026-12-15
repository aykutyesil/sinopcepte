/** Gönderi metnini düz yazı, #etiket ve @etiket parçalarına ayırır (gösterim için). */
export type Token = { kind: "text"; text: string } | { kind: "tag"; text: string; tag: string } | { kind: "mention"; text: string; handle: string };

const RE = /(^|[^\p{L}\p{N}_.@#])([#@])([\p{L}\p{N}_.]{2,30})/gu;

export function tokenize(body: string): Token[] {
  const out: Token[] = [];
  let last = 0;
  for (const m of body.matchAll(RE)) {
    const sigil = m[2];
    const word = m[3].replace(/\.+$/, "");
    if (sigil === "@" && (word.length < 3 || !/^[A-Za-z0-9_.]+$/.test(word))) continue;
    const start = (m.index ?? 0) + m[1].length;
    if (start > last) out.push({ kind: "text", text: body.slice(last, start) });
    const text = sigil + word;
    out.push(sigil === "#" ? { kind: "tag", text, tag: text } : { kind: "mention", text, handle: word.toLowerCase() });
    last = start + text.length;
  }
  if (last < body.length) out.push({ kind: "text", text: body.slice(last) });
  return out;
}

/** Yazı kutusunda imlecin hemen önündeki "@yarım" kelime (öneri için); yoksa null. */
export function mentionAtCursor(value: string, cursor: number): { start: number; prefix: string } | null {
  const m = /(^|\s)@([A-Za-z0-9_.]{0,30})$/.exec(value.slice(0, cursor));
  return m ? { start: cursor - m[2].length - 1, prefix: m[2].toLowerCase() } : null;
}
