#!/usr/bin/env bash
# Shared helpers. Sourced by the other scripts.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$ROOT/out"

# Teaching aid: print docker commands right before they run. Silence with: make TRACE=0 <target>
exec 3>&2
_echo_cmd() { [ "${TRACE:-1}" = 1 ] && { printf '  $'; printf ' %q' "$@"; printf '\n'; } >&3 || true; }
docker() { _echo_cmd docker "$@"; command docker "$@"; }

say()  { printf '%s\n' "$*"; }
die()  { printf '❌ %s\n' "$*" >&2; exit 1; }
warn() { printf '⚠️  %s\n' "$*"; }

# shellcheck disable=SC1091
[ -f "$ROOT/.env" ] && { set -a; . "$ROOT/.env"; set +a; }

# Every name this lab uses. clean.sh removes exactly these.
LAB_CONTAINERS="borrowed borrowed2 board ghost"
LAB_IMAGES="board:v1 board:v2 board:ghost"
LAB_VOLUMES="board-data"
BASE_IMAGES="nginx:alpine python:3.14 python:3.14-slim postgres:18-alpine"

require_student() {
  [[ "${STUDENT:-}" =~ ^[a-z][a-z0-9]{1,15}$ ]] && [ "$STUDENT" != "yourname" ] ||
    die "STUDENT is not set. Run: make setup"
}

require_docker() {
  command -v docker >/dev/null 2>&1 || die "docker is not installed. Run: make prereqs"
  local problem
  if ! problem="$(command docker info 2>&1 >/dev/null)"; then
    case "$problem" in
      *"permission denied"*) die "Docker is running, but you may not use it yet. Run: sudo usermod -aG docker \$USER
   Then log out and back in (on WSL: 'wsl --shutdown' in PowerShell, and reopen Ubuntu)." ;;
      *) die "The docker command is here, but the Docker engine does not answer.
   Docker Desktop: start the app.  Colima: colima start.  Linux/WSL: sudo systemctl start docker
   Docker said: $problem" ;;
    esac
  fi
}

have_image()     { command docker image inspect "$1" >/dev/null 2>&1; }
have_container() { command docker container inspect "$1" >/dev/null 2>&1; }
image_id()       { command docker image inspect -f '{{.Id}}' "$1" 2>/dev/null || true; }

# The laptop port that leads to a container's port, e.g. host_port board 8000 -> 8000 (empty if not published).
host_port() { command docker port "$1" "$2/tcp" 2>/dev/null | head -1 | sed 's/.*://' || true; }

# One text field from a small JSON answer: json_text storage '{"storage": "sqlite"}' -> sqlite
json_text() { sed -n "s/.*\"$1\": \"\([^\"]*\)\".*/\1/p" <<<"$2"; }
