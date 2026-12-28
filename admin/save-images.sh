#!/usr/bin/env bash
# Saves the base images to one file, for a classroom with slow internet or a used-up Docker Hub allowance.
# The file holds images for THIS machine's CPU only. Make one on an Intel/AMD machine and one on an Apple Silicon Mac if you need both.
source "$(dirname "${BASH_SOURCE[0]}")/../scripts/lib.sh"
require_docker
arch="$(command docker version -f '{{.Server.Arch}}')"
file="$ROOT/admin/out/base-images-$arch.tar"
for i in $BASE_IMAGES; do have_image "$i" || docker pull "$i"; done
mkdir -p "$ROOT/admin/out"
# shellcheck disable=SC2086
docker save -o "$file" $BASE_IMAGES
say "✅ $(du -h "$file" | cut -f1)  $file"
say "   Students on $arch laptops load it with: make images FROM=<file>"
