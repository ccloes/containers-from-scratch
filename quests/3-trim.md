# ✂️ Quest 3: Trim it

> *The harbor charges by weight, the inspectors open every crate, and nobody unknown gets the master key.*

**You'll learn:** why the order of a Dockerfile matters, how to make images smaller, how secrets end up in images by accident, and why containers shouldn't run as root.

Your goal is a new image, `board:v2`, that fixes four problems. Take them in any order and rebuild after each:

```bash
docker build -t board:v2 app
```

Keep `board:v1`, because the check compares the two.

## 3.1 It's heavy

```bash
docker images board
docker images python
```

Nearly all of that weight is the base image: compilers and tools this app never uses. The same Python comes in a slimmer version.

**Do:** build from `python:3.14-slim`.

## 3.2 It's slow to rebuild

Change one word in `app/settings.py` and build again. Watch which steps say `CACHED` and which run again.

🔮 **Predict first:** you didn't touch `requirements.txt`. Will `pip install` run again?

Each instruction makes a **layer**. When one layer changes, Docker rebuilds it **and every layer after it**.

**Do:** reorder the Dockerfile so a code change doesn't reinstall the dependencies.

<details><summary>💡 Hint</summary>

You need two `COPY` instructions. What is the only file `pip install -r requirements.txt` needs?
</details>

## 3.3 It's carrying a secret

```bash
docker run --rm board:v1 ls -A
docker run --rm board:v1 cat .env
```

`make setup` put a pretend secret in `app/.env`. Git ignores that file. Docker doesn't read `.gitignore`, so `COPY . .` packed it, and everyone who gets the image gets the secret.

**Do:** create `app/.dockerignore`. It works much like `.gitignore`. Which other files in `app/` have no business in the image?

> ⚠️ Deleting the file with a later `RUN rm .env` would **not** help. It would still be in the earlier layer, just as a secret deleted in a new commit is still in Git's history.

## 3.4 It runs as root

```bash
docker run --rm board:v1 id
```

If someone breaks into the app, they're root inside the container. That makes everything they try next easier.

**Do:** create an ordinary user in the Dockerfile, and switch to it with `USER`.

<details><summary>💡 Hint 1: creating a user</summary>

`RUN useradd --no-create-home sailor`, and later `USER sailor`. Everything after `USER` runs as that user, so where should it go?
</details>

<details><summary>💡 Hint 2: "Permission denied" after switching users</summary>

Good, that's the lock working. By default the app writes its log to `/app/data`, and `/app` belongs to root. Give the user one folder of its own and tell the app about it:

* `mkdir /data && chown sailor /data` while you're still root
* `DATA_DIR=/data` as an environment variable (see `app/README.md`)

Use `/data` exactly. Quest 4 needs it.
</details>

## 🏁 Check

Replace the running container with your new image, then check:

```bash
docker rm -f board
docker run -d --name board -p 8000:8000 board:v2
make verify-trim
```

🏅 **Trimmer**.

<details><summary>🤔 Think about it</summary>

* Your real secret really did get into an image you pushed. What do you do first: delete the image, or replace the secret?
* Smaller images download faster. Why else do security people like them?
* You fixed the order of the layers for *code* changes. What still triggers a full reinstall?
</details>

☕ Good place for a break. ➡️ [Quest 4: Where did my data go?](4-keep.md)
