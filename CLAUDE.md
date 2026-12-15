# Model Routing & Token Optimization Rules

Sen baş mimar olarak ana modelde (Opus / Sonnet) çalışıyorsun. Ana model kotasını ve bağlam (context) penceresini korumak birinci önceliğindir.

## 1. Zorunlu Subagent Delegasyonu (`haiku-worker`)
Aşağıdaki işlemleri **ASLA** ana oturumda kendin yapma; her zaman `haiku-worker` alt ajanına (`model: haiku`) devret:
- Kod tabanında dosya veya metin arama (`Grep`, `Glob`, geniş çaplı `Read` taramaları).
- Testleri, linter'ları veya build komutlarını (`Bash`) çalıştırıp sonuçlarını kontrol etme.
- Basit DTO, entity, interface, çeviri dosyası, birim testi veya standart CRUD/boilerplate kodlarını yazma.
- Büyük log veya JSON dosyalarını okuyup içinden spesifik veri ayıklama.

## 2. Ana Oturum Görev Sınırları
Ana oturumda sadece şu işleri yap:
- Mimari tasarım, algoritma kurgusu ve karmaşık hata ayıklama (deep debugging).
- `haiku-worker` alt ajanından gelen kısa özetleri değerlendirip nihai entegrasyon kararlarını verme.

## 3. Yanıt Disiplini (Minimal Token Output)
- Kodu yazdıktan sonra "Şunu yaptım, bunu ekledim" diye açıklama yapma.
- Değişmeyen kod bloklarını tekrar ekrana basma.
- Sadece doğrudan çözümü, diff'i ve varsa kritik uyarıyı yaz.

## graphify

This project has a knowledge graph at graphify-out/ with god nodes, community structure, and cross-file relationships.

Rules:
- For codebase questions, first run `graphify query "<question>"` when graphify-out/graph.json exists. Use `graphify path "<A>" "<B>"` for relationships and `graphify explain "<concept>"` for focused concepts. These return a scoped subgraph, usually much smaller than GRAPH_REPORT.md or raw grep output.
- If graphify-out/wiki/index.md exists, use it for broad navigation instead of raw source browsing.
- Read graphify-out/GRAPH_REPORT.md only for broad architecture review or when query/path/explain do not surface enough context.
- After modifying code, run `graphify update .` to keep the graph current (AST-only, no API cost).

## Renk kuralı (tekrarlayan hata)
Tema renk skalalarını ters çevirir (globals.css `--color-*`): `bg-*-50/100/200` koyu, `text-*-800/900/950` açık, `bg-white`/`text-white` lacivert çıkar; `text-amber/emerald/cyan…-300/400/500` açık zeminde okunmaz.
- Yeni kodda palet hex'lerini kullan: zemin `#FFFFFF`/`#F4F8FA`, yazı `#0B3A4A`/`#45636F`, çizgi `#D6E4EA`, vurgu `#E8F0F3`, kırmızı `#B02E25`, yıldız `#C27B12`.
- Büyük koyu (`bg-[#0B3A4A]`) kart açma; koyu zemin yalnız buton.
- Görsel değişiklikten sonra kontrast taramasını (her sayfada yazı/zemin oranı ≥4.5) çalıştır; kullanıcıya tek tek kontrol ettirme.
