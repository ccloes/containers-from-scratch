# 🔗 Quest 5: Two is company

> *One ship is a boat. Two that know each other's names are a fleet.*

**You'll learn:** how to describe several containers in one file, how they find each other by name, and why "started" isn't the same as "ready".

The app can keep its log in PostgreSQL instead of a file. You *could* type two long `docker run` commands and a `docker network create`. Instead you'll write it all down once, in a Compose file.

First make room, since port 8000 can only be used once:

```bash
docker rm -f board
```

## 5.1 Write `compose.yaml`

Create it in the **top folder** of this repo. Here is the skeleton. Every `???` is yours:

```yaml
services:
  board:
    build: app
    image: board:v2
    ports:
      - ???
    environment:
      DATABASE_URL: postgresql://ship:${DB_PASSWORD}@???:5432/ship

  db:
    image: postgres:18-alpine
    environment:
      POSTGRES_USER: ship
      POSTGRES_DB: ship
      POSTGRES_PASSWORD: ${DB_PASSWORD}
    volumes:
      - ???:/var/lib/postgresql

volumes:
  ???:
```

`${DB_PASSWORD}` comes from your `.env`, which Compose reads by itself. That's how the password stays out of a file you'd commit.

🔮 **Predict first:** the database is in *another* container. What goes in the middle of `DATABASE_URL`? Would `localhost` work?

<details><summary>💡 Hint</summary>

Compose puts all services on one private network, where each service's **name** works as its address. `localhost` would mean the `board` container itself.
</details>

## 5.2 Start the fleet

```bash
docker compose up -d
docker compose ps -a
docker compose logs board
```

🔮 **Predict first:** will both be running?

Probably not. Read the log, look at which one started first, and then run `docker compose up -d` a second time. Why does it work now?

## 5.3 Started isn't ready

The database needs a few seconds before it accepts connections, and the app doesn't wait. Running the command twice isn't a fix.

**Do:** two additions.

1. A `healthcheck` on `db`, so Docker can tell when it's *ready*. PostgreSQL ships with a command for that: `pg_isready`.
2. A `depends_on` on `board` that waits until `db` is **healthy**, not just started.

Then prove it from zero:

```bash
docker compose down
docker compose up -d
```

<details><summary>💡 Hint 1: the healthcheck</summary>

```yaml
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -h localhost -U ship"]
      interval: 2s
      retries: 15
```
Here `localhost` *is* right: the check runs inside the `db` container.
</details>

<details><summary>💡 Hint 2: waiting for it</summary>

```yaml
    depends_on:
      db:
        condition: ???
```
Look up the possible conditions in the [Compose file reference](https://docs.docker.com/reference/compose-file/services/#depends_on).
</details>

## 5.4 Poke it

* `docker compose exec board getent hosts db` shows the address behind the name.
* `docker compose stop db`, then load the page. What does the app do? Bring it back with `docker compose start db`.
* Write a log entry, then `docker compose down` and `up -d`. Is it still there?
* `docker compose down -v` is a different story. What does `-v` do? (Look it up *before* you try it.)

## 🏁 Check

```bash
make verify-company
```

🏅 **Fleet Captain**. Now make room for Quest 6: `docker compose down`

<details><summary>🤔 Think about it</summary>

* Your laptop can't reach the database, but the app can. Why is that a good default?
* If the database restarts at 3 a.m., `depends_on` won't help. What should the app itself do?
* Your colleague clones the repo. Which commands do they need to get the whole fleet running?
</details>

➡️ [Quest 6: Dead on arrival](6-ghost.md)
