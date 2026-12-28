#!/usr/bin/env bash
# Removes what this lab made, by name, and nothing else.   YES=1 skips the question.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
require_docker
cd "$ROOT"
say "🧹 This removes, if they exist:"
say "   containers  $LAB_CONTAINERS"
say "   volumes     $LAB_VOLUMES"
say "   images      $LAB_IMAGES"
[ -f compose.yaml ] && say "   everything started by compose.yaml, including the database's data"
say "   The base images ($BASE_IMAGES) stay."
if [ "${YES:-0}" != 1 ]; then
  read -r -p "Type yes to go ahead: " answer
  [ "$answer" = yes ] || die "Nothing removed."
fi
if [ -f compose.yaml ]; then docker compose down -v --remove-orphans || warn "Compose could not clean up, see above"; fi
for c in $LAB_CONTAINERS; do if have_container "$c"; then docker rm -f "$c"; fi; done
for v in $LAB_VOLUMES; do if command docker volume inspect "$v" >/dev/null 2>&1; then docker volume rm "$v"; fi; done
for i in $LAB_IMAGES; do if have_image "$i"; then docker rmi "$i"; fi; done
say "✅ Clean. To free the base images as well: docker rmi $BASE_IMAGES"
