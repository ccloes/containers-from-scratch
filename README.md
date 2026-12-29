# 🐳 Containers from Scratch: the Night Dock

**Goal:** by the end of this session you have **packed a web app into an image that runs the same on every laptop**, connected it to a **database**, kept its data safe, and worked out **why a dead container died**.

You'll use [Docker](https://docs.docker.com/get-started/docker-overview/), and you'll type the real commands yourself.

> **The story.** The good ship *Mainline* has a status board. It runs perfectly on the harbor master's laptop, and nowhere else. You're the new night shift on the dock: pack it, trim it, keep its log dry, and give it company. Finish before 02:10, because that's when the other ship drifts in.

| Quest | Badge | You'll learn |
|---|---|---|
| [1. Borrow a container](quests/1-borrow.md) | ⚓ Deckhand | images, containers, port mapping |
| [2. Pack your own](quests/2-pack.md) | 📦 Packer | Dockerfiles, layers, build context, start command |
| [3. Trim it](quests/3-trim.md) | ✂️ Trimmer | layer caching, slim images, secrets, running as non-root |
| [4. Where did my data go?](quests/4-keep.md) | 🗄️ Log Keeper | throwaway containers, volumes |
| [5. Two is company](quests/5-company.md) | 🔗 Fleet Captain | Compose, networks, finding services by name, readiness |
| [6. Dead on arrival](quests/6-ghost.md) | 👻 Ghostbreaker | `logs`, `inspect`, `exec`, exit codes |
| [Side quests](quests/side-quests.md) *(optional)* | | your image on your EC2 server, health checks, bind mounts |

The help fades as you go: Quest 1 gives you every command, Quest 6 gives you only a symptom.

```mermaid
flowchart LR
    df["📄 Dockerfile + app/<br/>the recipe"] -- "docker build" --> img["📦 image<br/>board:v2<br/>packed and read-only"]
    img -- "docker run" --> c1
    subgraph laptop["Your laptop"]
        web["🌐 browser<br/>localhost:8000"]
        subgraph net["private network (Compose)"]
            c1["🟢 container: board<br/>listens on 0.0.0.0:8000"]
            db["🟢 container: db<br/>PostgreSQL :5432"]
        end
        vol[("🗄️ volume<br/>outlives every container")]
    end
    web -- "-p 8000:8000" --> c1
    c1 -- "finds it by name: db" --> db
    db --- vol
```

**Two rules to remember all day:** *a running container never changes to match your files, so build a new image and run a new container*, and *anything worth keeping goes in a volume*. More in [`docs/CONCEPTS.md`](docs/CONCEPTS.md); every command is on one page in [`docs/CHEATSHEET.md`](docs/CHEATSHEET.md).

---

## Step 0: Open the lab (before the session!)

The easiest way is the **dev container**: every tool this lab needs, the same on macOS, Windows and Linux. The downloads are large, so please do Step 0 and Step 1 at home.

1. Install three things:
   * **Docker**: [Docker Desktop](https://docs.docker.com/get-started/get-docker/), or on Linux [Docker Engine](https://docs.docker.com/engine/install/) with Compose
   * [**VS Code**](https://code.visualstudio.com/) with the [**Dev Containers** extension](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers)
   * **git**
2. Get the code: `git clone https://github.com/ccloes/containers-from-scratch` (or on the repo page **Code → Download ZIP**)
3. Open the folder in VS Code and choose **Reopen in Container**. (No question? Press `F1` and type *Reopen in Container*.)
4. The first start takes a few minutes. It ends with `✅ Docker ...`. Then open a terminal in VS Code: that's where you type everything from here on.

The dev container has **its own Docker inside**. Nothing you do in this lab touches other containers on your laptop, and `docker ps` starts out empty. Pages on `localhost:8000` still open in your normal browser, because VS Code forwards the ports.

**Can't install Docker?** On the repo page choose **Code → Codespaces**. That opens the same dev container in your browser, on GitHub's machines (your GitHub account has a limited free allowance).

> 💼 **On a work laptop?** Docker Desktop is free for personal use and education, but larger companies need a paid plan for commercial use. Check [the license](https://docs.docker.com/subscription/desktop-license/), or use Colima (macOS) or Docker Engine (Linux and WSL2), which don't have that condition.

<details><summary><b>🔧 Rather work directly on your own machine?</b></summary>

You need **git**, **make**, **curl** and **Docker** with Buildx and Compose. `make prereqs` helps you install them.

**macOS**
```bash
xcode-select --install              # gives you git + make
# Install Homebrew from https://brew.sh, then:
git clone https://github.com/ccloes/containers-from-scratch && cd containers-from-scratch
make prereqs                        # shows you two ways to get Docker. Pick one:
```
* `make prereqs WITH=desktop`: **Docker Desktop**, an app with a window. Open it once after installing.
* `make prereqs WITH=colima`: **Colima**, free and open source, command line only. After a reboot, run `colima start`.

**Windows**

Use WSL2 (a real Ubuntu inside Windows). In PowerShell **as Administrator**:
```powershell
wsl --install -d Ubuntu     # reboot when asked, then open "Ubuntu" from the Start menu
```
Then inside Ubuntu, follow the Linux steps. Afterwards close Ubuntu, run `wsl --shutdown` in PowerShell, and open Ubuntu again.

Already have Docker Desktop? Turn on **Settings → Resources → WSL integration** for Ubuntu instead, and skip `make prereqs`.

**Linux**
```bash
sudo apt-get update && sudo apt-get install -y git make
git clone https://github.com/ccloes/containers-from-scratch && cd containers-from-scratch
make prereqs                # Ubuntu. On other distros it points you to Docker's own guide
```
Log out and back in afterwards.
</details>

## Step 1: Clock in

Run these one at a time:
```bash
make setup        # asks for your crew name, invents a database password → .env
make images       # downloads the four base images (about 640 MB to download, 2.4 GB on disk). Do this BEFORE class
make check        # ✅ Docker works, base images are here
```

## Step 2: The quests

Do them in order, in pairs if you can. The `make verify-*` commands only *look* at your work and award badges. They never build, start or delete anything for you.

```bash
make quest        # your badges so far
make help         # every command
```

**Done this before?** Skim Quests 1 and 2, start at [Quest 3](quests/3-trim.md) (you still need `board:v1`: `docker build -t board:v1 -f solutions/Dockerfile.v1 app`), and pair up for Quest 6.

When you see 🔮 **Predict first**, say your guess out loud before you run the command. Being wrong is where the learning is.

## Step 3: Clean up

```bash
make clean        # removes this lab's containers, volumes and images, by name. Asks first
```

Using the dev container? Close VS Code's window first if you want everything gone, then on your laptop run `docker compose -f .devcontainer/compose.yaml down -v` in this folder. That removes the lab's own Docker with everything in it, so you can skip `make clean`.

`make clean` leaves the base images, your `Dockerfile` and your `compose.yaml`. It prints the command that removes the base images too. Nothing in this lab runs in the cloud, so nothing costs money if you forget.

## Troubleshooting

| Symptom | Fix |
|---|---|
| The dev container doesn't start | Is Docker running on your laptop? Then `F1` → *Dev Containers: Rebuild Container*. Company laptops sometimes forbid *privileged* containers, which this one needs: use Codespaces, or work directly on your machine |
| In the dev container, `docker images` doesn't show what's on your laptop | That's on purpose: the lab has its own Docker. Run `make images` in the VS Code terminal |
| `permission denied while trying to connect to the Docker daemon` | Log out and back in after `make prereqs` (WSL: `wsl --shutdown` in PowerShell). Still there? `sudo usermod -aG docker $USER`, then again |
| `Cannot connect to the Docker daemon` / `failed to connect to the docker API` | The engine isn't running. Open Docker Desktop, or `colima start`, or `sudo systemctl start docker` |
| `port is already allocated` / `address already in use` | Something uses that port, often your previous quest. `docker ps`, then `docker rm -f <name>`. Or choose another laptop port: `-p 9000:8000` |
| `The container name "/board" is already in use` | `docker rm -f board` first. Stopped containers keep their name |
| I changed a file and nothing happened | Rebuild the image **and** replace the container |
| `Connection reset by peer` or an empty reply | The port is published, but the app doesn't listen where you think. `docker logs board` |
| `toomanyrequests` when downloading | The whole room shares one Docker Hub allowance. `docker login` with a free account, or `make images FROM=<file>` with a file from your instructor |
| `pip install` fails with a certificate error | A company network is inspecting traffic. Use another network, or ask your instructor |
| `password authentication failed for user "ship"` | The database remembers the password it was created with. If you ran `make setup FORCE=1` since, start it fresh: `docker compose down -v` (this deletes the practice data) |
| PostgreSQL exits and mentions `/var/lib/postgresql/data` | Since version 18 the volume goes on `/var/lib/postgresql`, without `/data`. Many tutorials show the old path |

## Instructors

See [`docs/INSTRUCTOR.md`](docs/INSTRUCTOR.md). The short version: `cd admin && make test` plays the whole lab on your machine in about a minute, and `make save-images` puts the downloads on a USB stick.

## Layout

```
.devcontainer/        the dev container: your tools, and a Docker of its own
app/                  the ship's status board: a small Python web app (you add the Dockerfile)
quests/               the quests, one page each
scripts/              setup, checks, badges, cleanup
solutions/            one good answer per quest (spoilers!)
out/                  your scratch folder (git-ignored)
admin/                instructor console, and the ghost ship's secrets (spoilers!)
docs/                 concepts, cheat sheet, instructor guide
.env.sample           template for your personal .env (make setup)
Makefile              student commands (make help)
```
