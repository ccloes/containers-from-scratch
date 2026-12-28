# 🗄️ Quest 4: Where did my data go?

> *A crate is replaced without a second thought. The captain's log must never be.*

**You'll learn:** that containers are disposable, and how a volume keeps the data that isn't.

From here on you get fewer commands. You've used nearly everything you need, and `docker run --help` and [the cheat sheet](../docs/CHEATSHEET.md) have the rest.

## 4.1 Lose it

1. With `board` running from `board:v2`, open <http://localhost:8000> and write a log entry.
2. 🔮 **Predict first:** which of these will lose the entry? Then try them in this order.
   * `docker restart board`
   * deleting the container and running a new one from the same image
3. Compare that with your guess from Quest 1.4.

Replacing containers is not a rare accident. It's how every update works: new image, new container, old one deleted. So anything worth keeping has to live somewhere else.

## 4.2 Keep it

A **volume** is storage that Docker manages separately from any container.

1. Create one called `board-data`.
2. Run `board` again with that volume mounted on the folder where the app keeps its log.
3. Write an entry. Delete the container. Run a new one the same way. Is the entry still there?

<details><summary>💡 Hint 1</summary>

`docker volume create NAME`, then `docker run ... -v NAME:/folder/in/the/container ...`
</details>

<details><summary>💡 Hint 2: it still disappears</summary>

Which folder does the app write to in `board:v2`? You chose it in Quest 3. `docker exec board ls -l /data` shows whether the file is there.
</details>

## 🏁 Check

```bash
make verify-keep
```

The check compares two times: when the oldest entry was written, and when the container was created. An entry older than its container must have come from outside it.

🏅 **Log Keeper**.

<details><summary>🤔 Think about it</summary>

* `docker rm -f board` leaves the volume alone. What removes it, and why does Docker make that a separate step?
* A volume survives a deleted container. Does that make it a backup?
* What could go wrong if two containers write to the same volume at once?
</details>

➡️ [Quest 5: Two is company](5-company.md)
