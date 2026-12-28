#!/usr/bin/env bash
# Plays the whole lab in a temporary copy, using solutions/. Every check must refuse the usual mistakes AND accept good work.
# Refuses to start if this machine already has containers or images from the lab, so it can't destroy anyone's work.
source "$(dirname "${BASH_SOURCE[0]}")/../scripts/lib.sh"
export TRACE=0
require_docker
for c in $LAB_CONTAINERS; do have_container "$c" && die "Container '$c' exists. Run 'make clean' in the main folder first."; done
for i in $LAB_IMAGES; do have_image "$i" && die "Image '$i' exists. Run 'make clean' in the main folder first."; done
command docker volume inspect board-data >/dev/null 2>&1 && die "Volume 'board-data' exists. Run 'make clean' in the main folder first."

WORK="$(mktemp -d)/night-dock-test"; LOG="$(mktemp)"
mkdir -p "$WORK"
(cd "$ROOT" && tar cf - --exclude .git --exclude admin/out .) | tar xf - -C "$WORK"
# Start like a fresh clone, whatever this copy of the repo already holds.
rm -rf "$WORK"/{.env,.quest,compose.yaml} "$WORK"/app/{.env,.dockerignore,Dockerfile,data} "$WORK/out/autopsy.md"
cd "$WORK"
unset STUDENT DB_PASSWORD
finish() {
  code=$?
  YES=1 bash scripts/clean.sh >/dev/null 2>&1 || true
  rm -rf "$(dirname "$WORK")"
  if [ "$code" = 0 ]; then say "✅ The whole lab works on this machine."; else say "❌ Dry run failed. Last output:"; tail -20 "$LOG"; fi
}
trap finish EXIT

accepts() { make -s --no-print-directory "$1" >"$LOG" 2>&1 || { say "❌ make $1 should have passed: $2"; exit 1; }; say "  ✅ $1 accepts: $2"; }
refuses() { # refuses TARGET MISTAKE EXPECTED_WORDS
  if make -s --no-print-directory "$1" >"$LOG" 2>&1; then say "❌ make $1 should have refused: $2"; exit 1; fi
  grep -q "$3" "$LOG" || { say "❌ make $1 refused '$2' for the wrong reason (expected: $3)"; exit 1; }
  say "  ✅ $1 refuses: $2"
}
quiet() { "$@" >"$LOG" 2>&1; }
run_board() { command docker rm -f board >/dev/null 2>&1 || true; quiet docker run -d --name board -p 8000:8000 "$@"; }
write_entry() { quiet curl -fsS --retry 5 --retry-all-errors -d "author=test&message=$1" http://localhost:8000/log; }

say "🧭 Setup"
quiet env STUDENT=tester make -s --no-print-directory setup
accepts check "a finished setup"

say "🧭 Quest 1"
refuses verify-borrow "no container" "no container called"
quiet docker run -d --name borrowed nginx:alpine
refuses verify-borrow "no published port" "does not publish"
quiet docker rm -f borrowed
quiet docker run -d --name borrowed -p 8080:80 nginx:alpine
sleep 1
refuses verify-borrow "the original page" "doesn't mention"
quiet docker exec borrowed sh -c 'echo "<h1>tester was here</h1>" > /usr/share/nginx/html/index.html'
accepts verify-borrow "a changed page"
quiet docker rm -f borrowed

say "🧭 Quest 2"
refuses verify-pack "no Dockerfile" "no app/Dockerfile"
grep -v '^ENV HOST' solutions/Dockerfile.v1 >app/Dockerfile
quiet docker build -t board:v1 app
run_board board:v1
refuses verify-pack "listening on 127.0.0.1" "does not answer properly"
cp solutions/Dockerfile.v1 app/Dockerfile
quiet docker build -t board:v1 app
refuses verify-pack "a container from the old image" "not started from the current"
run_board board:v1
accepts verify-pack "the solution"

say "🧭 Quest 3"
quiet docker tag board:v1 board:v2
refuses verify-trim "an image that is not smaller" "under half"
sed 's/^FROM.*/FROM python:3.14-slim/' solutions/Dockerfile.v1 >app/Dockerfile
quiet docker build -t board:v2 app
refuses verify-trim "code copied before the dependencies" "still reinstalls"
grep -v '^USER' solutions/Dockerfile.v2 >app/Dockerfile
quiet docker build -t board:v2 app
refuses verify-trim "running as root" "runs as root"
cp solutions/Dockerfile.v2 app/Dockerfile
quiet docker build -t board:v2 app
run_board board:v2
refuses verify-trim "a secret in the image" "contains your secrets"
cp solutions/dockerignore app/.dockerignore
quiet docker build -t board:v2 app
run_board board:v2
accepts verify-trim "the solution"

say "🧭 Quest 4"
refuses verify-keep "no volume" "does not use a volume"
run_board -v board-data:/wrong board:v2
write_entry one; sleep 1
run_board -v board-data:/wrong board:v2
write_entry two
refuses verify-keep "a volume in the wrong place" "nothing has been proved"
run_board -v board-data:/data board:v2
write_entry three
refuses verify-keep "an entry that hasn't outlived anything" "nothing has been proved"
sleep 1
run_board -v board-data:/data board:v2
accepts verify-keep "the solution"
quiet docker rm -f board

say "🧭 Quest 5"
refuses verify-company "no compose.yaml" "no compose.yaml"
cp solutions/compose.yaml compose.yaml
refuses verify-company "nothing started" "is not running"
quiet docker compose up -d
accepts verify-company "the solution"
write_entry compose
quiet docker compose down
quiet docker compose up -d
curl -fsS --retry 5 --retry-delay 1 --retry-all-errors http://localhost:8000/health >"$LOG" 2>/dev/null
grep -q '"entries": 1' "$LOG" || { say "❌ The database lost its entry after 'docker compose down'"; exit 1; }
say "  ✅ the database keeps its entry after 'docker compose down'"
quiet docker compose down

say "🧭 Quest 6"
quiet make -s --no-print-directory mystery
quiet docker run -d --name ghost -p 8000:8000 board:ghost
sleep 1
refuses verify-ghost "the image as received" "exited, not running"
quiet docker rm -f ghost
quiet docker run -d --name ghost -p 8000:8000 -e SHIP_CONFIG=/etc/ship/harbor.conf board:ghost
sleep 1
refuses verify-ghost "only the first fault fixed" "no page reaches"
quiet docker rm -f ghost
quiet docker run -d --name ghost -p 8000:8080 -e SHIP_CONFIG=/etc/ship/harbor.conf board:ghost
sleep 1
refuses verify-ghost "no autopsy" "write down what happened"
cp quests/autopsy-template.md out/autopsy.md
refuses verify-ghost "an empty autopsy" "still empty"
sed 's/^\(\*\*[A-Z].*:\*\*\)$/\1 It was code 1/' quests/autopsy-template.md >out/autopsy.md
refuses verify-ghost "the wrong exit code" "not the exit code"
sed 's/^\(\*\*[A-Z].*:\*\*\)$/\1 It was code 78/' quests/autopsy-template.md >out/autopsy.md
accepts verify-ghost "the solution"
quiet make -s --no-print-directory quest
grep -q '6/6 badges' "$LOG" || { say "❌ Not all badges were awarded"; exit 1; }
say "  ✅ six badges"
