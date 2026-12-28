#!/usr/bin/env bash
# quest.sh            show your badges
# quest.sh award NAME record a badge (called by verify.sh)
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
DIR="$ROOT/.quest"

ORDER=(borrow pack trim keep company ghost)
# (case statements instead of associative arrays: macOS ships bash 3.2)
title() {
  case "$1" in
    borrow)  echo "⚓ Deckhand       — ran someone else's image and changed what it serves" ;;
    pack)    echo "📦 Packer         — packed the app into an image of your own" ;;
    trim)    echo "✂️  Trimmer        — made it smaller, quicker to rebuild, and not root" ;;
    keep)    echo "🗄️  Log Keeper     — kept data safe when its container was deleted" ;;
    company) echo "🔗 Fleet Captain  — ran an app and a database as one" ;;
    ghost)   echo "👻 Ghostbreaker   — found out why a dead container died" ;;
    *) die "unknown badge: $1" ;;
  esac
}

case "${1:-show}" in
  award)
    name="${2:?badge name}"; t="$(title "$name")"
    mkdir -p "$DIR"
    if [ ! -f "$DIR/$name" ]; then
      touch "$DIR/$name"
      say ""; say "🏅 BADGE UNLOCKED: $t"
    fi
    say ""
    ;;
  show)
    say "🎮 Your quest log${STUDENT:+ ($STUDENT)}"
    n=0
    for b in "${ORDER[@]}"; do
      if [ -f "$DIR/$b" ]; then say "  ✅ $(title "$b")"; n=$((n + 1)); else say "  ⬜ $(title "$b")"; fi
    done
    say "  $n/${#ORDER[@]} badges"
    if [ "$n" = "${#ORDER[@]}" ]; then say "  👑 The Night Dock is yours. Every ship sails the same from every port."; fi
    ;;
  *) die "usage: quest.sh [show|award NAME]" ;;
esac
