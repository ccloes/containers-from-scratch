#!/usr/bin/env bash
# Checks Docker, Compose and Buildx work, and that your settings are in place.
#   check.sh --tools   only the tools (the dev container runs this when it is created)
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
command -v curl >/dev/null 2>&1 || die "curl is not installed. Run: make prereqs"
require_docker
command docker buildx version >/dev/null 2>&1 || die "Docker is missing its build tool (buildx). Run: make prereqs"
command docker compose version >/dev/null 2>&1 || die "Docker is missing Compose v2 ('docker compose', with a space). Run: make prereqs"
docker_version="Docker $(command docker version -f '{{.Server.Version}}') on $(command docker version -f '{{.Server.Os}}/{{.Server.Arch}}'), Compose $(command docker compose version --short)"
if [ "${1:-}" = --tools ]; then
  command -v make >/dev/null 2>&1 || die "make is not installed"
  say "✅ $docker_version"
  say "➡️  Next: make setup"
  exit 0
fi
require_student
[ "${DB_PASSWORD:-change-me}" != change-me ] || die "DB_PASSWORD is not set. Run: make setup FORCE=1"
say "✅ $docker_version, crew name '$STUDENT'"

missing=""
for i in $BASE_IMAGES; do have_image "$i" || missing="$missing $i"; done
if [ -n "$missing" ]; then warn "Not downloaded yet:$missing.  Run: make images"; else say "✅ Base images are here"; fi

for p in 8000 8080; do
  if (exec 4<>"/dev/tcp/127.0.0.1/$p") 2>/dev/null; then
    warn "Something already answers on port $p. If it isn't this lab, stop it, or use another laptop port, e.g. -p 9000:8000"
  fi
done
say "➡️  Next: make quest shows where you are. The quests start at quests/1-borrow.md"
