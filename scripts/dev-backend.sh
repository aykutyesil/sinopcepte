#!/usr/bin/env bash
# Backend'i localde çalıştırır (Postgres Docker'da: docker compose up -d db).
set -euo pipefail
cd "$(dirname "$0")/.."
set -a; source .env; set +a
export DB_URL="jdbc:postgresql://localhost:${DB_PORT:-5432}/sinopcepte"
export TZ=Europe/Istanbul
cd backend
exec mvn -q spring-boot:run -Dspring-boot.run.jvmArguments="-Duser.timezone=Europe/Istanbul"
