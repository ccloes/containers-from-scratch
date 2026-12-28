# 👻 Quest 6: Dead on arrival

> *02:10. A ship drifts into the dock with nobody at the wheel. The day shift's note says: "Worked yesterday."*

```bash
make mystery
docker run -d --name ghost -p 8000:8000 board:ghost
```

**Symptom:** <http://localhost:8000> doesn't load.

**Your job:** get the ghost ship's page to load in your browser, then explain why it didn't.

**Rules of the night shift**

* You don't have the Dockerfile and you can't rebuild the image. Everything can be fixed from the outside, with the right `docker run`.
* No peeking in `admin/`.
* Change one thing at a time, and write down what you see. You'll need it.

That's all you get. Work in pairs. If you're stuck for more than five minutes, open **one** hint.

<details><summary>💡 Hint 1: where to look first</summary>

Your warm-up answer from Quest 1 still works. Is it running? What did it say? How did it end?

`docker ps -a`, `docker logs`, and `docker inspect -f '{{.State.ExitCode}}' ghost`
</details>

<details><summary>💡 Hint 2: the log doesn't say enough</summary>

It complains about a configuration. How would a container be *told* where its configuration is? `docker inspect ghost` shows everything the image sets, including its environment variables.
</details>

<details><summary>💡 Hint 3: I need to look inside, but it won't stay up</summary>

`docker exec` needs a running container. You can start a fresh one from the same image with a different first command:

`docker run --rm -it --entrypoint sh board:ghost`
</details>

<details><summary>💡 Hint 4: it stays up now, but the page still doesn't load</summary>

That's a second fault. Fixing the first one only made it visible. `docker exec` works now. Which port is the program *really* using, and which one did you publish?
</details>

## 📝 The autopsy

A fix nobody understands will be needed again. Write yours down:

```bash
cp quests/autopsy-template.md out/autopsy.md
```

Fill in the five lines. For "Next time", write what would have caught this before it left the dock.

## 🏁 Check

```bash
make verify-ghost
```

🏅 **Ghostbreaker**, and 👑 the Night Dock is yours.

<details><summary>🤔 Think about it (after you've solved it)</summary>

* The exit code wasn't 1. Why would a program choose a specific number? (`docs/CHEATSHEET.md` lists common ones.)
* How much of the lost Dockerfile can you recover with `docker history --no-trunc board:ghost`? What does that say about hiding secrets in images?
* What did the image *say* about its port, and what was true? Which should you believe?
</details>

➡️ Done early? [Side quests](side-quests.md). Otherwise, [clean up](../README.md#step-3-clean-up).
