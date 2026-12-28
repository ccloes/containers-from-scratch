#!/usr/bin/env bash
# Creates your .env from .env.sample.   (make setup)
#   make setup            asks for your crew name, invents a database password
#   make setup FORCE=1    start over
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV="$ROOT/.env"; SAMPLE="$ROOT/.env.sample"; APP_ENV="$ROOT/app/.env"
die() { printf '❌ %s\n' "$*" >&2; exit 1; }
say() { printf '%s\n' "$*"; }
FORCE=0
case "${1:-}" in "") ;; --force) FORCE=1 ;; *) die "usage: setup-env.sh [--force]" ;; esac

if command -v git >/dev/null 2>&1 && git -C "$ROOT" rev-parse --git-dir >/dev/null 2>&1; then
  git -C "$ROOT" ls-files --error-unmatch .env >/dev/null 2>&1 && die ".env is tracked by git! Run: git rm --cached .env"
  git -C "$ROOT" check-ignore -q .env || die ".env is NOT git-ignored. Add '.env' to .gitignore first."
fi

if [ -f "$ENV" ] && [ "$FORCE" = 0 ]; then
  say "ℹ️  .env already exists, leaving it alone (make setup FORCE=1 to start over)."
else
  student="${STUDENT:-}"
  if [ -t 0 ]; then
    say "🐳 Welcome to the Night Dock."
    read -r -p "  Crew name (lowercase, e.g. alice): " student
  fi
  [[ "$student" =~ ^[a-z][a-z0-9]{1,15}$ ]] && [ "$student" != yourname ] ||
    die "A crew name is 2-16 lowercase letters or digits and starts with a letter. Try again: make setup"
  password="$(od -An -N12 -tx1 /dev/urandom | tr -d ' \n')"
  umask 077
  sed -e "s|^export STUDENT=.*|export STUDENT=$student|" \
      -e "s|^export DB_PASSWORD=.*|export DB_PASSWORD=$password|" "$SAMPLE" >"$ENV"
  say "📄 Created .env (git-ignored, only you can read it)"
fi

# A pretend secret next to the app. Quest 3 asks where it ended up.
if [ ! -f "$APP_ENV" ]; then
  printf '%s\n' "# A pretend secret for Quest 3. It opens nothing." "API_KEY=this-is-a-FAKE-secret" >"$APP_ENV"
  say "📄 Created app/.env with a pretend secret (also git-ignored)"
fi
say "✅ Next: make check"
