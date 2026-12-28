# ⚓ Quest 1: Borrow a container

> *First night on the dock. Before you pack your own cargo, open a crate somebody else packed.*

**You'll learn:** the difference between an image and a container, what `-p` does, and that a container is just a process with walls around it.

**Warm-up, no notes (2 minutes):** a service on a server is dead. What are the first three commands you would run? Write them down. You'll need the same instincts in Quest 6.

## 1.1 Run one

```bash
docker run -d --name borrowed -p 8080:80 nginx:alpine
curl http://localhost:8080
```

That's a working web server, and you installed nothing on your laptop.

| Part | Meaning |
|---|---|
| `run` | create a new container from an image and start it |
| `-d` | detached: run in the background and give me my prompt back |
| `--name borrowed` | a name you choose. Without it Docker invents one, like `grumpy_hopper` |
| `-p 8080:80` | connect port **8080 on your laptop** to port **80 in the container**. Always `outside:inside` |
| `nginx:alpine` | the **image**: a packed, read-only filesystem plus instructions for starting it |

## 1.2 Look around

```bash
docker ps                      # what is running
docker logs borrowed           # what it printed. Your curl is in there
docker exec borrowed ps        # run a command INSIDE the running container
```

🔮 **Predict first:** your laptop runs hundreds of processes. How many will that last command show?

Only nginx's own, and nginx is process number **1**. The container can't see the rest of your machine. But it isn't a small virtual machine either:

```bash
docker run --rm nginx:alpine uname -r      # the kernel version inside a container
docker run --rm nginx:alpine uname -r      # and inside another one
```

Same kernel. Containers share the host's kernel, which is why they start in under a second. (On Linux, compare with `uname -r` on your laptop. On macOS and Windows, Docker runs a small Linux virtual machine, and that's the kernel you see.)

`--rm` means "delete this container when it finishes".

## 1.3 One image, many containers

```bash
docker run -d --name borrowed2 -p 8081:80 nginx:alpine
docker ps
curl http://localhost:8081
```

An image is the recipe, a container is one cake. You now have two cakes.

## 1.4 Change one of them

```bash
source .env       # puts $STUDENT in your shell
docker exec borrowed sh -c "echo '<h1>$STUDENT was here</h1>' > /usr/share/nginx/html/index.html"
```

🔮 **Predict first:** what will each of these show?

```bash
curl http://localhost:8080
curl http://localhost:8081
```

Each container has its own private, writable layer on top of the shared image. You wrote in one of them.

Now stop and start it:

```bash
docker stop borrowed
docker ps              # gone?
docker ps -a           # not gone, only stopped
docker start borrowed
curl http://localhost:8080
```

Your change survived a **stop**. Would it survive the container being **deleted**? Make a guess and remember it until Quest 4.

## 🏁 Check

```bash
make verify-borrow
```

🏅 **Deckhand**. Then tidy up:

```bash
docker rm -f borrowed borrowed2       # -f stops them first
```

<details><summary>🤔 Think about it</summary>

* Two containers both listen on port 80 and don't collide. Why not? What *would* collide?
* `docker images` still lists `nginx:alpine` after you removed both containers. Why?
* What would `docker run -p 80:8080 nginx:alpine` do, and why would the page not load?
</details>

➡️ [Quest 2: Pack your own](2-pack.md)
