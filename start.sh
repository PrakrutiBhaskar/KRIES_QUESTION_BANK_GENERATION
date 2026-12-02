#!/bin/sh
# Container entrypoint: sanity-check DATABASE_URL (never prints the password),
# clean common paste mistakes, run migrations, then start the API.
set -e

raw="${DATABASE_URL-__UNSET__}"

if [ "$raw" = "__UNSET__" ]; then
  echo "ERROR: DATABASE_URL is not set on this service."
  echo "Env var names containing 'DATA' or 'SUPA':"; env | cut -d= -f1 | grep -i -E 'data|supa' || echo "  (none)"
  exit 1
fi

# Strip whitespace, wrapping quotes, and an accidental 'DATABASE_URL=' prefix.
url=$(printf '%s' "$raw" | tr -d '\r\n' | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' \
      -e "s/^DATABASE_URL=//" -e 's/^"//' -e 's/"$//' -e "s/^'//" -e "s/'\$//")

# Accept the plain Supabase forms and add the async driver.
case "$url" in
  postgresql+asyncpg://*) ;;
  postgresql://*) url="postgresql+asyncpg://${url#postgresql://}" ;;
  postgres://*)   url="postgresql+asyncpg://${url#postgres://}" ;;
esac

scheme="${url%%://*}"
echo "DATABASE_URL check: length=${#url}, scheme='${scheme}', has_at_sign=$(case "$url" in *@*) echo yes;; *) echo no;; esac)"

case "$url" in
  postgresql+asyncpg://*@*) ;;
  *)
    echo "ERROR: DATABASE_URL must look like postgresql+asyncpg://USER:PASSWORD@HOST:5432/postgres"
    echo "       (raw value length was ${#raw}; an empty value means the variable is blank in Render)."
    exit 1 ;;
esac

export DATABASE_URL="$url"
alembic upgrade head
exec uvicorn app.main:app --host 0.0.0.0 --port "${PORT:-10000}"
