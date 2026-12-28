#!/usr/bin/env bash
# Forget badges and scratch files in out/. Never touches Docker, or the Dockerfile and compose.yaml you wrote.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
if [ -d .quest ]; then find .quest -type f -delete && rmdir .quest; fi
find out -mindepth 1 ! -name .gitkeep -delete
echo "🧽 Badges and out/ cleared. Your containers, images and files are untouched (make clean removes the Docker parts)."
