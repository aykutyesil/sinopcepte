"""Yerel veritabanını paylaşılabilir hale getirip scripts/db/sinopcepte.sql dosyasına yazar.

Kişisel veri çıkmaz: e-postalar <kullanıcı>@ornek.test olur, tüm şifreler seed test şifresine
(seed kullanıcı 'deniz'in hash'i) eşitlenir, telefon/instagram silinir, oturum ve şifre sıfırlama
kayıtları hiç yazılmaz.

Kullanım (proje kökünde, .env yüklüyken): python scripts/db/export.py
"""
import os, subprocess, sys, shutil, glob

OUT = os.path.join(os.path.dirname(__file__), "sinopcepte.sql")
SKIP_DATA = ["spring_session", "spring_session_attributes", "password_reset_token"]

def pg_bin(name):
    found = shutil.which(name)
    if found:
        return found
    for d in sorted(glob.glob(r"C:\Program Files\PostgreSQL\*\bin"), reverse=True):
        p = os.path.join(d, name + ".exe")
        if os.path.exists(p):
            return p
    sys.exit(f"{name} bulunamadı")

env = dict(os.environ, PGPASSWORD=os.environ.get("DB_PASSWORD", "sinopcepte"))
user = os.environ.get("DB_USERNAME", "sinopcepte")
base = ["-h", "localhost", "-p", "5432", "-U", user, "-d", "sinopcepte"]

seed_hash = subprocess.run([pg_bin("psql"), *base, "-Atc", "select password_hash from app_user where username='deniz'"],
                           env=env, capture_output=True, text=True, check=True).stdout.strip()
if not seed_hash.startswith("$2"):
    sys.exit("seed şifre hash'i okunamadı")

args = [pg_bin("pg_dump"), *base, "--no-owner", "--no-privileges", "--encoding=UTF8"]
for t in SKIP_DATA:
    args += ["--exclude-table-data", t]
dump = subprocess.run(args, env=env, capture_output=True, check=True).stdout.decode("utf-8")

def scrub(table, row, cols):
    f = row.split("\t")
    c = {n: i for i, n in enumerate(cols)}
    if table == "app_user":
        f[c["email"]] = f"{f[c['username']]}@ornek.test"
        f[c["password_hash"]] = seed_hash
        f[c["phone"]] = "\\N"
        f[c["instagram"]] = "\\N"
    elif table in ("venue_claim_request", "business_lead"):
        f[c["phone"]] = "\\N"
    return "\t".join(f)

out, table, cols = [], None, None
for line in dump.splitlines():
    if table:
        if line == "\\.":
            table = None
        else:
            line = scrub(table, line, cols)
    elif line.startswith("COPY public."):
        name = line.split()[1].split(".")[1]
        if name in ("app_user", "venue_claim_request", "business_lead"):
            table = name
            cols = [x.strip().strip('"') for x in line[line.index("(") + 1:line.index(")")].split(",")]
    out.append(line)

# Eski PostgreSQL sürümlerinde (16/17) bilinmeyen ayar satırı yüklemeyi bozmasın.
# psql 18'in \restrict satırlarını eski psql tanımaz; yükleme bizim betikle yapılır.
text = "\n".join(l for l in out if not l.startswith(("SET transaction_timeout", "\\restrict", "\\unrestrict"))) + "\n"
open(OUT, "w", encoding="utf-8", newline="\n").write(text)
print(f"yazıldı: {OUT} ({len(text)//1024} KB)")
