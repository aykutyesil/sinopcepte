# 🌊 SinopCepte | Şehir & Gece Hayatı Portalı

Sinop şehrinin canlı etkinliklerini, maç yayınlarını, 7/24 açık taksilerini, gece tekel kuryelerini, çiçekçilerini ve **günün nöbetçi eczanesini** tek bir merkezde toplayan şehir rehberi.

---

## 🚀 Özellikler

* **🚨 Nöbetçi Eczane & Yol Tarifi:** Sinop Merkez nöbetçi eczanesi her sabah 08:30'da (TSİ) backend tarafından otomatik çekilir; harita ve tek dokunuşla arama.
* **🌤️ Canlı Hava Durumu:** Open-Meteo üzerinden canlı sıcaklık.
* **⚽ Canlı Etkinlikler & Maç Yayını:** Mekanların maç yayınları, akustik performanslar ve DJ sahneleri.
* **🚖 7/24 Taksi & Gece İhtiyaçları:** Taksi, gece açık tekel ve çiçekçiler; tek tıkla arama / WhatsApp.
* **🔎 Türkçe Arama:** İ/ı/ş/ğ/ü/ö/ç duyarsız arama ve kategori filtreleri.
* **👤 Üyelik & Profil:** Rumuz veya e-posta ile giriş, Sinop temalı avatarlar, biyo, Instagram, gizlilik ayarları, hesap silme.
* **🛠️ Yönetim Paneli:** Etkinlik ve mekan ekleme/silme (sunucu tarafı oturum + CSRF korumalı).
* **📱 Mobil uyumlu** koyu tema ("Canlı Radar" tasarımı).

---

## 🧱 Mimari

```
tarayıcı ──► nginx (:FRONTEND_PORT, tek giriş) ──► Next.js (frontend/) ──/api/*──► Spring Boot (backend/) ──► PostgreSQL
                                                                                      └─ 08:30 TSİ nöbetçi eczane işi
```

| Klasör | İçerik |
|---|---|
| `frontend/` | Next.js 16 (App Router, TypeScript, Tailwind 4) |
| `backend/` | Spring Boot 4.1, Java 17, Flyway, Spring Security. Ayrıntı: [backend/README.md](backend/README.md) |
| `nginx/` | Kenar vekili. Gerçek istemci IP'sini yazar; hız sınırı buna dayanır |
| `scripts/` | Seed çıkarma, ekran görüntüsü, uçtan uca duman testi, hız sınırı kontrolü |
| `legacy/` | Eski statik HTML sürümü ve 4 tasarım varyasyonu (referans) |
| `docs/` | Eski/yeni ekran görüntüleri ve eşdeğerlik listesi |

---

## ▶️ Yerelde Çalıştırma (Docker YOK)

> **Proje bitene kadar Docker kullanmıyoruz.** Her şey bilgisayarda doğrudan çalışır:
> PostgreSQL + backend (Spring Boot) + frontend (Next.js). `docker-compose.yml` ve `docker-*.bat` dosyalarına dokunma, sonra lazım olacak.

### ⚡ Kısa yol (önerilen)

Proje kökünde PowerShell'de:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\kurulum.ps1
```
```powershell
powershell -ExecutionPolicy Bypass -File scripts\baslat.ps1
```

`kurulum.ps1` programları kontrol eder (eksikse nasıl kurulacağını yazar), veritabanını açar, örnek verileri (`scripts/db/sinopcepte.sql`: mekanlar, menüler, görseller, Akış gönderileri…) yükler, `.env` oluşturur ve `npm install` çalıştırır. `baslat.ps1` backend'i ve siteyi iki pencerede açar.
Veritabanını sıfırdan yeniden yüklemek için `kurulum.ps1 -Sifirla` (yereldeki veriyi siler). Örnek verideki tüm hesapların şifresi aynıdır; Oğuzhan'a sor.

Aşağıdaki adımlar elle yapmak isteyenler için.

### 1. Bir kere kurulacaklar

| Program | Sürüm | Not |
|---|---|---|
| **PostgreSQL** | 16 veya üstü | Kurulumda port **5432** kalsın |
| **Java (JDK)** | 17 | `java -version` ile kontrol et |
| **Node.js** | 24 | `node -v` ile kontrol et |

Maven kurmana gerek yok, backend klasöründeki `mvnw` kendisi indirir.

### 2. Veritabanını hazırla (bir kere)

pgAdmin'de ya da `psql -U postgres` ile:

```sql
CREATE USER sinopcepte WITH PASSWORD 'sinopcepte';
CREATE DATABASE sinopcepte OWNER sinopcepte;
```

Tabloları elle açma. Backend ilk açılışta hepsini kendisi kurar (Flyway).

### 3. `.env` dosyası (bir kere)

Proje kökünde:

```powershell
copy .env.example .env
```

`.env` içinde `DB_USERNAME=sinopcepte`, `DB_PASSWORD=sinopcepte` yap, `ADMIN_USERNAME` / `ADMIN_PASSWORD` için kendi admin bilgini yaz.
`DB_PORT` Docker içindir, yerelde kullanılmaz (veritabanı hep 5432). `.env` git'e girmez, şifreni kimse görmez.

### 4. Her seferinde: iki terminal aç

**Terminal 1, backend** (Git Bash ile, proje kökünden):

```bash
cd backend
set -a; . ../.env; set +a
./mvnw spring-boot:run
```

`Started SinopcepteApplication` yazısını görünce hazırdır (ilk seferde birkaç dakika sürer). Adresi `http://localhost:8080`.

**Terminal 2, frontend** (proje kökünden):

```bash
cd frontend
npm install
npm run dev
```

`npm install` yalnız ilk seferde ve `package.json` değişince gerekir. Site: **http://localhost:3000**

### 5. Repoyu pull'ladıktan sonra

1. Açık terminallerde `Ctrl+C` ile ikisini de durdur.
2. Yukarıdaki iki komutu yeniden çalıştır. Yeni veritabanı değişiklikleri backend açılırken kendiliğinden uygulanır.
3. `package.json` değiştiyse frontend'de bir kere `npm install`.

### Sık görülen sorunlar

| Belirti | Çözüm |
|---|---|
| Backend `Connection refused ... 5432` | PostgreSQL servisi çalışmıyor. Windows'ta Hizmetler'den `postgresql` servisini başlat. |
| `password authentication failed` | `.env` içindeki `DB_USERNAME` / `DB_PASSWORD`, 2. adımda açtığın kullanıcıyla aynı değil. |
| `Port 8080 was already in use` | Eski backend hâlâ açık. Görev Yöneticisi'nde `java.exe`'yi kapat ya da o terminalde `Ctrl+C`. |
| Site açılıyor ama hiçbir şey kaydetmiyor / boş | Backend kapalı. Terminal 1'e bak. |
| Mekan, profil gibi sayfalar ana sayfaya atıyor | Giriş yapmamışsın, bu bilerek böyle. Önce giriş yap. |
| `Flyway ... checksum mismatch` | Eski bir migration dosyası değiştirilmiş. Dosyayı geri al, yeni değişikliği yeni bir `V<sayı>__...sql` dosyasına yaz. |

---

## ✅ Doğrulama

```bash
cd backend && ./mvnw -q verify
```
> Not: `verify` bazı testler için Docker (Testcontainers) ister; Docker olmadığı için o testler çalışmaz. Kod derleniyor mu diye `./mvnw -q test-compile` yeter.
```bash
cd frontend && npm run build && npm run typecheck && npm run lint && npm run test
```
Backend ve frontend çalışırken (proje kökünde):
```bash
node scripts/smoke.mjs --n7
```

`scripts/ratelimit-check.mjs` hız sınırının sahte IP başlığıyla aşılamadığını ölçer; çalıştıran IP'nin girişini 10 dakika kilitler (sonra backend'i durdurup yeniden başlat).

---

## ⚠️ Canlıya Çıkmadan Önce

* HTTPS: nginx'te sertifika ayarı ve `.env`'de `SESSION_COOKIE_SECURE=true`.
* KVKK aydınlatma metni (`/kvkk` şu an TASLAK) ve kayıt onay ifadesi hukukçu kontrolünden geçmeli.
* E-posta doğrulama ve şifre sıfırlama yok (e-posta altyapısı gerekiyor).

---

## 🗺️ Yol Haritası

Ayrıntı: [ROADMAP.md](ROADMAP.md). Çalışma planı ve durum: [graph.md](graph.md), [progress.md](progress.md).

* ✅ **Kullanıcı Giriş & Profil**
* ⏸️ **Swarm Check-In:** ertelendi.
* ⏸️ **"Okeye 4. Aranıyor" ilanları:** karar bekliyor.
* ❌ **Gizli İtiraf Paneli:** şimdilik kapsam dışı.
* 🆕 **SNÜ Kampüs & Not Paylaşımı:** yol haritasına eklendi, başlanmadı.
* 🆕 **Ortak Taksi & Masraf Paylaşımı:** yol haritasına eklendi, başlanmadı.

---

## 📄 Lisans
MIT License © 2026 Aykut Yeşil
