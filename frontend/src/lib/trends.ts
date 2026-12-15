/** Akıştaki paylaşımlardan "gündem" çıkarır: önce #etiketler, yoksa en çok geçen anlamlı kelimeler. */
export interface Trend {
  term: string;
  count: number;
}

const STOP = new Set(
  "acaba ama ancak artık aslında ayrıca bana bazı belki ben beni benim bile bir biraz birçok birşey biz bize bizi bizim bu buna bunda bundan bunu bunun burada çok çünkü da daha de değil diye dolayı en gibi göre hala hem hep hepsi her hiç için ile ise işte kadar kendi ki kim mı mi mu mü nasıl ne neden nerede niye o olan olarak oldu olsun ona onlar onu onun öyle sadece sanki sen seni siz şey şimdi şu şuna tabi tüm ve veya ya yani yine yok zaten gibi diğer bütün kez evet hayır".split(
    " ",
  ),
);

const lower = (s: string) => s.toLocaleLowerCase("tr-TR");

export function extractTrends(texts: readonly string[], limit = 6): Trend[] {
  const tags = new Map<string, { term: string; docs: number }>();
  const words = new Map<string, { term: string; docs: number }>();
  for (const t of texts) {
    const seenTags = new Set<string>();
    for (const m of t.matchAll(/#([\p{L}\p{N}_]{2,30})/gu)) {
      const k = lower(m[1]);
      if (seenTags.has(k)) continue;
      seenTags.add(k);
      const e = tags.get(k) ?? { term: `#${m[1]}`, docs: 0 };
      e.docs++;
      tags.set(k, e);
    }
    const seenWords = new Set<string>();
    for (const m of t.replace(/#[\p{L}\p{N}_]+/gu, " ").matchAll(/[\p{L}]{4,}/gu)) {
      const k = lower(m[0]);
      if (STOP.has(k) || seenWords.has(k)) continue;
      seenWords.add(k);
      const e = words.get(k) ?? { term: m[0][0].toLocaleUpperCase("tr-TR") + m[0].slice(1).toLocaleLowerCase("tr-TR"), docs: 0 };
      e.docs++;
      words.set(k, e);
    }
  }
  const rank = (m: Map<string, { term: string; docs: number }>, min: number) =>
    [...m.values()]
      .filter((e) => e.docs >= min)
      .sort((a, b) => b.docs - a.docs || a.term.localeCompare(b.term, "tr"))
      .map((e) => ({ term: e.term, count: e.docs }));
  const out = rank(tags, 1);
  for (const w of rank(words, 2)) {
    if (out.length >= limit) break;
    out.push(w);
  }
  return out.slice(0, limit);
}

/** Arama: Türkçe büyük/küçük harf duyarsız, # olmadan da etiketi bulur. */
export function matchesQuery(text: string, query: string): boolean {
  const q = lower(query.trim()).replace(/^#/, "");
  return !q || lower(text).includes(q);
}
