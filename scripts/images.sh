#!/usr/bin/env bash
# images.sh [FILE]   Download the lab's base images, or load them from a file your instructor made.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
require_docker
file="${1:-}"
if [ -n "$file" ]; then
  [ -f "$file" ] || die "File not found: $file"
  docker load -i "$file"
else
  for i in $BASE_IMAGES; do
    docker pull "$i" || die "Could not download $i.
   'toomanyrequests' means this network has used up Docker Hub's free downloads for now. Either:
     docker login                      (a free account has its own allowance)
     make images FROM=<file.tar>       (ask your instructor for the file)"
  done
fi
missing=""
for i in $BASE_IMAGES; do have_image "$i" || missing="$missing $i"; done
[ -z "$missing" ] || die "Still missing:$missing"
say "✅ All base images are here. You could do most of this lab on a plane."
