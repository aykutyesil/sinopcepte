# ⚠️ ÖNCE BUNU OKU: Projeyi ilk kez / pull'dan sonra çalıştırma

Kullanıcı projeyi çalıştırmak istediğinde (ilk kez ya da pull'dan sonra) sırayla şunları yap; Docker KULLANMA:

1. Proje kökünde kurulum betiğini çalıştır. Eksik program varsa betik hangi `winget` komutuyla kurulacağını yazar; o komutu çalıştırıp betiği yeniden başlat.
   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts\kurulum.ps1
   ```
   PostgreSQL yoksa betik onu kendisi kurar ve yönetici şifresini `.env`'ye (PG_SUPER_PASSWORD) yazar; kullanıcıdan yalnız Windows onay penceresine Evet demesi beklenir. PostgreSQL zaten kuruluysa betik `postgres` yönetici şifresini sorar: bunu kullanıcıya sor.
2. Başlat:
   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts\baslat.ps1
   ```
   Backend penceresinde `Started SinopcepteApplication` görünce site http://localhost:3000 adresindedir.
3. Pull'dan sonra veritabanını Oğuzhan'ınkiyle birebir aynı yapmak için (yereldeki veriyi SİLER, kullanıcıya sormadan yapma):
   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts\kurulum.ps1 -Sifirla
   ```

Giriş: örnek verideki bütün hesapların (admin, deniz, mert, oguzhan…) şifresi aynıdır; şifreyi Oğuzhan'a sor, bu dosyaya yazma.
Veritabanı yedeği `scripts/db/sinopcepte.sql`; yenilemek için `python scripts/db/export.py` (.env yüklüyken). Yedekte gerçek e-posta/telefon/şifre yoktur, öyle kalmalı.

# Model Routing & Token Optimization Rules

Sen baş mimar olarak **Gemini 4 Argon** modelinde çalışıyorsun. Argon kotasını ve bağlam (context) penceresini korumak birinci önceliğindir.

## 1. Zorunlu Subagent Delegasyonu (`invoke_subagent`)
Aşağıdaki işlemleri **ASLA** ana oturumda kendin yapma; her zaman `invoke_subagent` aracını kullanarak `flash-worker` alt ajanına (`model: "flash"`) devret:
- Kod tabanında dosya veya metin arama (`grep_search`, geniş çaplı `view_file` taramaları).
- Testleri, linter'ları veya build komutlarını çalıştırıp sonuçlarını kontrol etme.
- Basit DTO, entity, interface, çeviri dosyası, birim testi veya standart CRUD/boilerplate kodlarını yazma.
- Büyük log veya JSON dosyalarını okuyup içinden spesifik veri ayıklama.

## 2. Ana Oturum (Argon) Görev Sınırları
Ana oturumda sadece şu işleri yap:
- Mimari tasarım, algoritma kurgusu ve karmaşık hata ayıklama (deep debugging).
- `flash-worker` alt ajanından gelen kısa özetleri değerlendirip nihai entegrasyon kararlarını verme.

## 3. Yanıt Disiplini (Minimal Token Output)
- Kodu yazdıktan sonra "Şunu yaptım, bunu ekledim" diye açıklama yapma.
- Değişmeyen kod bloklarını tekrar ekrana basma.
- Sadece doğrudan çözümü, diff'i ve varsa kritik uyarıyı yaz.

## Projeyi çalıştırma (Docker YOK)
Proje bitene kadar Docker kullanılmaz. Docker, `docker compose` ya da Testcontainers isteyen komut önerme/çalıştırma.
Kurulum ve çalıştırma adımları README.md'deki "Yerelde Çalıştırma" bölümünde; kullanıcı "çalıştır", "açılmıyor" derse önce oraya bak.
- Veritabanı: yerel PostgreSQL, `localhost:5432`, veritabanı ve kullanıcı `sinopcepte`. `.env`'deki `DB_PORT` Docker içindir, kullanma.
- Backend: `backend/` içinde `.env` yüklenip `./mvnw spring-boot:run` (port 8080). Migration'lar açılışta otomatik uygulanır; eski `V*.sql` dosyasını asla değiştirme, yeni dosya ekle.
- Frontend: `frontend/` içinde `npm run dev` (port 3000). `/api/*` istekleri backend'e gider.
- Kontrol: frontend'de `npx tsc --noEmit`, `npm run lint`, `npm test`; backend'de `./mvnw -q test-compile`.
- `.env` içindeki değerleri ekrana yazma, commit'leme.

