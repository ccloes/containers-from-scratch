#!/usr/bin/env bash
# verify.sh borrow|pack|trim|keep|company|ghost   Checks that you really did a quest, then awards the badge.
# It only LOOKS at your containers and images. It never creates, changes or removes any: you do that by hand.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
require_student
require_docker
award() { bash "$ROOT/scripts/quest.sh" award "$1"; }

need_running() { # need_running NAME HINT
  have_container "$1" || die "There is no container called '$1'. $2"
  local state; state="$(docker inspect -f '{{.State.Status}}' "$1")"
  [ "$state" = running ] || die "Container '$1' is $state, not running. See why: docker logs $1"
}

need_port() { # need_port NAME CONTAINER_PORT -> sets PORT
  PORT="$(host_port "$1" "$2")"
  [ -n "$PORT" ] || die "Container '$1' does not publish its port $2, so your laptop cannot reach it.
   Ports are chosen when a container is created: remove it (docker rm -f $1) and run it again with -p <laptop port>:$2"
}

need_health() { # need_health NAME -> sets PORT and HEALTH
  need_port "$1" 8000
  local try
  for try in 1 2 3 4 5; do
    HEALTH="$(curl -fsS --max-time 5 "http://localhost:$PORT/health" 2>/dev/null)" && break
    [ "$try" = 5 ] || sleep 1
  done
  [ -n "$HEALTH" ] || die "'$1' is running, but http://localhost:$PORT/health does not answer properly.
   Read 'docker logs $1'. Which address does the app say it is listening on? From inside a container, 127.0.0.1 means the container itself."
  say "✅ http://localhost:$PORT/health answers: $HEALTH"
}

runs_image() { # runs_image CONTAINER IMAGE
  [ "$(docker inspect -f '{{.Image}}' "$1")" = "$(image_id "$2")" ] ||
    die "Container '$1' was not started from the current $2. Containers keep the image they were created from:
   docker rm -f $1, then docker run it again from $2"
}

case "${1:-}" in

borrow)
  need_running borrowed "Start one:  docker run -d --name borrowed -p 8080:80 nginx:alpine"
  image="$(docker inspect -f '{{.Config.Image}}' borrowed)"
  case "$image" in nginx*) say "✅ 'borrowed' runs from $image" ;; *) die "'borrowed' runs from $image, not nginx:alpine" ;; esac
  need_port borrowed 80
  page="$(curl -fsS --max-time 5 "http://localhost:$PORT/" 2>/dev/null)" || die "http://localhost:$PORT does not answer"
  grep -qi "$STUDENT" <<<"$page" || die "http://localhost:$PORT works, but the page doesn't mention '$STUDENT'. See Quest 1.4"
  say "✅ http://localhost:$PORT serves your page"
  award borrow
  ;;

pack)
  [ -f "$ROOT/app/Dockerfile" ] || die "There is no app/Dockerfile yet. That's the quest!"
  have_image board:v1 || die "There is no image board:v1 yet. Build it:  docker build -t board:v1 app"
  say "✅ Image board:v1 exists"
  need_running board "Run your image:  docker run -d --name board -p 8000:8000 board:v1"
  runs_image board board:v1
  need_health board
  award pack
  ;;

trim)
  have_image board:v1 || die "Keep board:v1 around, this check compares against it. Rebuild it from solutions/Dockerfile.v1 if it's gone."
  have_image board:v2 || die "There is no image board:v2 yet. Build it:  docker build -t board:v2 app"
  v1="$(docker image inspect -f '{{.Size}}' board:v1)"; v2="$(docker image inspect -f '{{.Size}}' board:v2)"
  [ $((v2 * 2)) -lt "$v1" ] || die "board:v2 is $((v2 / 1000000)) MB and board:v1 is $((v1 / 1000000)) MB. Get v2 under half of v1. What is it built FROM?"
  say "✅ Smaller: $((v1 / 1000000)) MB → $((v2 / 1000000)) MB"

  # History is newest first. The app's code must be copied AFTER (so listed before) the pip install.
  history="$(docker history --no-trunc --format '{{.CreatedBy}}' board:v2)"
  copy="$(grep -n '^COPY' <<<"$history" | head -1 | cut -d: -f1 || true)"
  pip="$(grep -n 'pip.* install' <<<"$history" | head -1 | cut -d: -f1 || true)"
  [ -n "$pip" ] || die "board:v2 never runs 'pip install'. The app needs what's in requirements.txt."
  [ -n "$copy" ] && [ "$copy" -lt "$pip" ] || die "Every code change still reinstalls the dependencies.
   Copy requirements.txt and install from it BEFORE you copy the rest of the app."
  say "✅ Quicker to rebuild: the code is copied after the dependencies are installed"

  user="$(docker image inspect -f '{{.Config.User}}' board:v2)"
  case "${user%%:*}" in "" | root | 0) die "board:v2 runs as root. Create a user in the Dockerfile and switch to it with USER." ;; esac
  say "✅ Runs as '$user', not root"

  need_running board "Run the new image:  docker run -d --name board -p 8000:8000 board:v2"
  runs_image board board:v2
  secrets="$(docker exec board find . -name '.env*')"
  [ -z "$secrets" ] || die "The image contains your secrets file: $secrets
   Anyone who gets the image can read it. Keep it out of the build with app/.dockerignore, then rebuild."
  say "✅ No .env inside the image"
  need_health board
  award trim
  ;;

keep)
  need_running board "Run board:v2 with a volume (Quest 4.2)"
  runs_image board board:v2
  volume="$(docker inspect -f '{{range .Mounts}}{{if eq .Type "volume"}}{{.Name}} {{end}}{{end}}' board)"
  [[ " $volume" == *" board-data "* ]] || die "'board' does not use a volume called board-data. Mounts are chosen when a container is created."
  say "✅ 'board' uses the volume board-data"
  need_health board
  oldest="$(json_text oldest_entry "$HEALTH")"
  [ -n "$oldest" ] || die "The log is empty. Write an entry at http://localhost:$PORT, then delete the container and run a new one."
  created="$(docker inspect -f '{{.Created}}' board)"; created="${created:0:19}"
  # Both are UTC in the same format, so comparing them as text compares them in time.
  [[ "${oldest:0:19}" < "$created" ]] || die "The oldest entry ($oldest) was written by THIS container (created ${created}Z), so nothing has been proved yet.
   Delete the container (docker rm -f board), run it again with the same volume, and check that the entry is still there.
   Is it gone every time? Then the app keeps its file somewhere other than where you mounted the volume."
  say "✅ An entry from $oldest outlived its container (this one was created ${created}Z)"
  award keep
  ;;

company)
  cd "$ROOT"
  [ -f compose.yaml ] || die "There is no compose.yaml in $ROOT yet. That's the quest!"
  docker compose config -q || die "compose.yaml has a mistake, see above"
  app="$(docker compose ps -q board)" || die "compose.yaml needs a service called 'board'"
  db="$(docker compose ps -q db)" || die "compose.yaml needs a service called 'db'"
  [ -n "$app" ] || die "The 'board' service is not running. Start everything: docker compose up -d   Then look: docker compose ps -a"
  [ -n "$db" ] || die "The 'db' service is not running. Start everything: docker compose up -d   Then look: docker compose ps -a"
  say "✅ Services 'board' and 'db' are running"
  need_health "$app"
  [ "$(json_text storage "$HEALTH")" = postgres ] || die "The app still keeps its log in a file. Give it a DATABASE_URL (see app/README.md)."
  say "✅ The app keeps its log in PostgreSQL"
  [ -z "$(docker port "$db")" ] || die "The database is published to your laptop's network. Only 'board' needs to reach it, and it can without 'ports:'."
  say "✅ The database is not published: only its neighbours can reach it"
  [ "$(docker inspect -f '{{if .State.Health}}{{.State.Health.Status}}{{end}}' "$db")" = healthy ] ||
    die "The database has no passing healthcheck, so Compose can't tell when it is ready. See the hints in Quest 5."
  say "✅ The database reports itself healthy"
  mounts="$(docker inspect -f '{{range .Mounts}}{{if eq .Type "volume"}}{{.Name}} {{end}}{{end}}' "$db")"
  named=""
  for m in $mounts; do [[ "$m" =~ ^[0-9a-f]{64}$ ]] || named="$m"; done
  [ -n "$named" ] || die "The database keeps its data in an unnamed volume, which the next 'docker compose down' leaves behind. Give it a named one."
  say "✅ Its data lives in the volume $named"
  # shellcheck disable=SC2016
  if grep -qF "${DB_PASSWORD:-change-me}" compose.yaml; then
    die 'Your password is written in compose.yaml, which goes into git. Use ${DB_PASSWORD}: Compose reads it from .env.'
  fi
  say "✅ No password in compose.yaml"
  award company
  ;;

ghost)
  have_image board:ghost || die "You haven't received the ghost ship yet. Run: make mystery"
  need_running ghost "Get it to stay up:  docker run -d --name ghost ... board:ghost"
  runs_image ghost board:ghost
  answered=""
  while read -r PORT; do
    [ -n "$PORT" ] || continue
    page="$(curl -fsS --max-time 5 "http://localhost:$PORT/" 2>/dev/null || true)"
    if grep -q 'ghost ship' <<<"$page"; then answered="$PORT"; break; fi
  done < <(docker port ghost | sed 's/.*://' | sort -u)
  [ -n "$answered" ] || die "'ghost' stays up now, but no page reaches your laptop. It's alive, so you can look inside."
  say "✅ The ghost ship answers on http://localhost:$answered"

  note="$OUT/autopsy.md"
  [ -f "$note" ] || die "Now write down what happened, in out/autopsy.md:  cp quests/autopsy-template.md out/autopsy.md"
  for field in Symptom "Exit code" "First cause" "Second cause" "Next time"; do
    grep -qE "^\*\*$field:\*\* *[^ ]" "$note" || die "out/autopsy.md: '$field' is still empty"
  done
  grep -qE '^\*\*Exit code:\*\*.*\b78\b' "$note" || die "out/autopsy.md: that's not the exit code the ghost died with.
   Run it again the way you first got it (without --rm) and ask: docker inspect -f '{{.State.ExitCode}}' <container>"
  say "✅ Your autopsy is complete"
  award ghost
  bash "$ROOT/scripts/quest.sh" show
  ;;

*) die "usage: verify.sh borrow|pack|trim|keep|company|ghost" ;;
esac
