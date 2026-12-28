# Cheat sheet

## Run

| Do this | Command |
|---|---|
| Run in the background, with a name and a port | `docker run -d --name board -p 8000:8000 board:v2` |
| Run one command and delete the container after | `docker run --rm board:v2 id` |
| Set an environment variable | `docker run -e NAME=value ...` |
| Mount a volume | `docker run -v board-data:/data ...` |
| Start with a different first command | `docker run --rm -it --entrypoint sh board:v2` |
| Stop, start | `docker stop board`, `docker start board` |
| Delete, even if running | `docker rm -f board` |

Options go **before** the image name. Anything after it is passed to the container as its command.

## Build

| Do this | Command |
|---|---|
| Build the folder `app` and name the result | `docker build -t board:v2 app` |
| See every step's output | `docker build --progress=plain -t board:v2 app` |
| Ignore the cache | `docker build --no-cache -t board:v2 app` |
| List images and sizes | `docker images` |
| See an image's layers | `docker history board:v2` |

## Find out what's wrong

| Question | Command |
|---|---|
| Is it running? Did it stop? | `docker ps -a` |
| What did it say? | `docker logs board` (add `-f` to follow) |
| How did it end? | `docker inspect -f '{{.State.ExitCode}}' board` |
| How is it set up? | `docker inspect board` |
| Which ports are published? | `docker port board` |
| What does it look like inside? | `docker exec -it board sh` (only while it runs) |
| Get a file out, even when stopped | `docker cp board:/path/file .` |

| Exit code | Usually means |
|---|---|
| 0 | The program finished normally. Was it supposed to? |
| 1 | The program reported an error. Read the logs |
| 125 | Docker itself refused, for example a wrong option |
| 126 | The start command was found but can't be executed |
| 127 | The start command doesn't exist in the image |
| 137 | Killed (128 + 9): out of memory, or it ignored `docker stop` |
| 143 | Asked to stop (128 + 15) and it did |
| Others | Chosen by the program. Look it up in its documentation |

## Compose

| Do this | Command |
|---|---|
| Start everything in `compose.yaml` | `docker compose up -d` |
| Rebuild images first | `docker compose up -d --build` |
| What's running? | `docker compose ps -a` |
| Logs of one service | `docker compose logs board` |
| Run a command in a service | `docker compose exec board sh` |
| Show the file with variables filled in (including passwords!) | `docker compose config` |
| Remove containers and network, keep volumes | `docker compose down` |
| Remove the volumes too. **Deletes the data** | `docker compose down -v` |
