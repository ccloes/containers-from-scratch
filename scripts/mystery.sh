#!/usr/bin/env bash
# Builds the broken image for Quest 6. No spoilers here, and please don't peek in admin/mystery/ until you're done.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
require_docker
command docker build -q -t board:ghost "$ROOT/admin/mystery" >/dev/null || die "Could not build the ghost ship"
say "🌫️  A ship drifts into the dock: image board:ghost"
say "   The night shift says it 'worked yesterday'. Nobody has the Dockerfile. Quest 6 is yours."
