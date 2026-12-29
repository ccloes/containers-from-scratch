# Instructor guide

This lab needs **no cloud account, no student keys and no secrets**. Your preparation is a dry run and making sure people download the images before class.

⚠️ This page, `admin/` and `solutions/` contain spoilers.

## Before class

| When | What |
|---|---|
| A week before | Send [`examples/student-welcome-message.md`](../examples/student-welcome-message.md). Ask everyone to finish Steps 0 and 1 of the README |
| A few days before | `cd admin && make test` plays all six quests in a temporary copy, including the common mistakes, and cleans up. It takes about a minute once the base images are downloaded |
| The day before | Ask who hasn't got a ✅ from `make check`. Installing Docker is what goes wrong, so don't leave it for class |
| Optional | `cd admin && make save-images` writes the base images to `admin/out/`, for USB sticks |

### Why the images matter

Docker Hub allows [100 downloads per six hours](https://docs.docker.com/docker-hub/usage/pulls/) for each internet address without a login (checked December 2026). A class behind one Wi-Fi shares one address, and each student needs four images, plus three to build the dev container. About 14 people starting from nothing can hit the limit, and the Wi-Fi may give up sooner. A free Docker account has its own allowance (`docker login`).

`make save-images` only saves images for your own machine's processor. If your class has both Intel/AMD laptops and Apple Silicon Macs, run it on one of each. Students load the file with `make images FROM=<file>`.

`pip install` in Quests 2 and 3 still needs internet, but only for a few megabytes.

### The dev container

`.devcontainer/` gives everyone the same tools: a `lab` container to work in, and an `engine` container that runs a separate Docker for the quests. Good to know:

* The engine is a *privileged* container, because Docker inside Docker needs that. Company policies may forbid it. Those students work directly on their machine, or in Codespaces.
* Its images are separate from the laptop's, so `make images` has to run **inside** the dev container. To use a file from a USB stick there, copy it into the repo's `out/` folder first.
* The dev container itself is a few hundred MB more to download, from Docker Hub and Ubuntu.

### Docker Desktop licensing

Docker Desktop is [free for personal use and education](https://docs.docker.com/subscription/desktop-license/), but larger companies need a paid plan for commercial use. If your participants use work laptops, point them to Colima or Docker Engine in the README.

## Running the session (≈2 hours)

| Time | What |
|---|---|
| 0:00 | Warm-up without notes: "A service is dead. Name the first three commands you'd run." Collect the answers on a board and leave them there for Quest 6 |
| 0:10 | Quest 1, together. Ask for each 🔮 prediction out loud |
| 0:30 | Quests 2 and 3, in pairs. Quest 2.4 fails for everyone on purpose. Give them a few minutes before you say anything |
| 1:00 | Break |
| 1:10 | Quests 4 and 5, in pairs |
| 1:40 | Quest 6. Symptom only. Walk around, and answer questions with questions |
| 1:55 | Exit card: one thing learned, one thing still unclear |

**Running late?** Quest 3.4 (non-root) and Quest 5.4 (poke it) can be homework. If you skip 3.4, `make verify-trim` won't pass, and Quest 4 needs `/data` from it, so hand out `solutions/Dockerfile.v2`. Don't cut Quest 6.

**Mixed group?** Experienced people start at Quest 3 and act as the second pair of eyes in Quest 6.

**One week later,** send a 10-minute challenge based on the exit cards. For example: "Here's a Dockerfile that reinstalls everything on each change. Fix it from memory."

## The traps, and what they teach

| Quest | What goes wrong on purpose | The point |
|---|---|---|
| 2 | The app listens on `127.0.0.1` | Published isn't the same as reachable |
| 3 | `app/.env` (a pretend secret from `make setup`) is copied into the image | The build context isn't filtered by `.gitignore` |
| 3 | After `USER`, the app can't write its log | Least privilege has a cost, and it's one line |
| 4 | The entry disappears with the container | Containers are replaced, not repaired |
| 5 | On first start the app exits because the database isn't accepting connections yet | Started isn't ready |

On a very fast or very slow machine the Quest 5 race can go the other way, and the app starts at the first try. Have the student run `docker compose down -v && docker compose up -d` to see it.

<details><summary><b>👻 Quest 6 solution</b></summary>

The image has two faults. Both can be fixed from `docker run`:

1. `SHIP_CONFIG` points at `/etc/ship/harbour.conf`, but the file is `harbor.conf`. The start script gives up with **exit code 78** (by convention, "configuration error").
2. That configuration makes the program listen on **8080**, while the image says `EXPOSE 8000`.

```bash
docker rm -f ghost
docker run -d --name ghost -p 8000:8080 -e SHIP_CONFIG=/etc/ship/harbor.conf board:ghost
```

A good path: `docker ps -a` (exited) → `docker logs ghost` (can't read its configuration) → `docker inspect ghost` (which file?) → `docker run --rm --entrypoint ls board:ghost /etc/ship` (which file is really there?) → fix → still no page → `docker exec ghost cat /etc/ship/harbor.conf` (which port?) → fix.

Setting `-e PORT=8000` doesn't work, because the configuration file overrides it. That's a nice question for a quick pair: "why didn't that help?"

To change the mystery for a returning group, edit `admin/mystery/` and run `make mystery` again.
</details>

## What the checks look at

`make verify-*` reads `docker inspect`, `docker history` and the app's `/health`. It never builds, starts or removes anything. Each prints the Docker commands it uses, so curious students can follow along (`TRACE=0` hides them).

The checks accept other solutions than ours: any base image that makes `board:v2` less than half the size of `board:v1`, any user name, any laptop port. The names `borrowed`, `board`, `ghost`, `board:v1`, `board:v2`, `board-data`, and the Compose services `board` and `db` are fixed.

## How it connects to the other labs

* **The app** is the status board from Git Together, plus a captain's log so that there is data to lose. `app/requirements.txt` exists only for PostgreSQL.
* **Linux Rescue** teaches the instincts Quest 6 needs: logs, ports, processes.
* **EC2 from Scratch** is where the first side quest runs the image.

## What has and hasn't been tested

* **Tested on Linux (Intel/AMD, Docker 29):** all six quests and their checks, with `make test`.
* **Tested the same way inside the dev container:** started with the official `devcontainer` command line tool on Linux, as a user whose ID differs from the container's.
* **Not tested:** VS Code's own window and port forwarding, the macOS and Windows/WSL2 install steps, Apple Silicon, GitHub Codespaces, and the EC2 side quest. Try the ones your participants will use.
