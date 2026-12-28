#!/usr/bin/env bash
# Installs Docker (engine, Buildx, Compose) and curl. Safe to re-run: skips what is already there.
#   macOS          make prereqs WITH=desktop   Docker Desktop (an app; check its license if you use it for work)
#                  make prereqs WITH=colima    Colima (free, command line only)
#   Ubuntu / WSL   make prereqs                Ubuntu's own docker.io packages
#   DRY_RUN=1 prints instead of running.
set -euo pipefail
DRY_RUN="${DRY_RUN:-0}"; WITH="${WITH:-}"
say() { printf '%s\n' "$*"; }
run() { if [ "$DRY_RUN" = 1 ]; then say "   [dry-run] $*"; else say "   \$ $*"; eval "$@"; fi; }
have() { command -v "$1" >/dev/null 2>&1; }
complete() { have docker && docker buildx version >/dev/null 2>&1 && docker compose version >/dev/null 2>&1; }
SUDO=""; [ "$(id -u)" -ne 0 ] && SUDO="sudo"
OS="$(uname -s)"
say "🧰 Installing prerequisites on $OS"

if complete && have curl; then
  say "✅ Docker, Buildx, Compose and curl are already installed. Next: make setup"
  exit 0
fi

case "$OS" in
  Darwin)
    have brew || { say "Install Homebrew from https://brew.sh first, then re-run 'make prereqs'."; exit 1; }
    case "$WITH" in
      desktop)
        run "brew install --cask docker-desktop"
        say "👉 Open the Docker app once and wait until it says it is running." ;;
      colima)
        run "brew install colima docker docker-buildx docker-compose"
        # Homebrew keeps Docker's plugins in its own folder, so link them where docker looks.
        run "mkdir -p ~/.docker/cli-plugins"
        run "ln -sfn \"\$(brew --prefix)/opt/docker-buildx/bin/docker-buildx\" ~/.docker/cli-plugins/docker-buildx"
        run "ln -sfn \"\$(brew --prefix)/opt/docker-compose/bin/docker-compose\" ~/.docker/cli-plugins/docker-compose"
        run "colima start" ;;
      *)
        say "Pick one:"
        say "  make prereqs WITH=desktop   Docker Desktop. Free for personal use, education and small companies;"
        say "                              larger companies need a paid plan: https://docs.docker.com/subscription/desktop-license/"
        say "  make prereqs WITH=colima    Colima. Free and open source, no window, same docker commands."
        exit 1 ;;
    esac
    ;;
  Linux)
    # shellcheck disable=SC1091
    distro="$(. /etc/os-release && echo "$ID")"
    if [ "$distro" != ubuntu ]; then
      say "On $distro, follow Docker's own guide, then run 'make check': https://docs.docker.com/engine/install/"
      exit 1
    fi
    run "$SUDO apt-get update"
    if have docker; then
      say "docker is here but Buildx or Compose is missing. If you installed Docker from docker.com, run:"
      say "   sudo apt-get install docker-buildx-plugin docker-compose-plugin"
      say "If it came from Ubuntu (docker.io), run:"
      say "   sudo apt-get install docker-buildx docker-compose-v2"
      exit 1
    fi
    run "$SUDO apt-get install -y curl make git docker.io docker-buildx docker-compose-v2"
    if [ "$(id -u)" -ne 0 ]; then
      run "$SUDO usermod -aG docker \"\$USER\""
      say "👉 Log out and back in so your new 'docker' group counts (on WSL: 'wsl --shutdown' in PowerShell, reopen Ubuntu)."
      say "   Good to know: whoever may use Docker can become root on this machine."
    fi
    ;;
  *) say "Unsupported OS '$OS'. On Windows use WSL2 (see README)."; exit 1 ;;
esac
[ "$DRY_RUN" = 1 ] || say "✅ Installed. Next: make setup"
