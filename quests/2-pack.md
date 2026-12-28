# 📦 Quest 2: Pack your own

> *The ship's status board runs perfectly on the harbor master's laptop and nowhere else. Pack it so that it runs the same in every port.*

**You'll learn:** how to write a Dockerfile, what layers and the build context are, and why `127.0.0.1` means something different inside a container.

## 2.1 Meet the app

It's in [`app/`](../app): a small Python web app with a crew list and a captain's log. Read [`app/README.md`](../app/README.md), then answer these before you write anything:

1. Which command starts it?
2. Which port does it listen on?
3. What has to be installed before it can run?

(If you have Python 3 on your laptop, try it: `cd app && python3 app.py`. If you don't, that's rather the point of today.)

## 2.2 Write the Dockerfile

A Dockerfile is the list of steps to build an image. Create `app/Dockerfile` with these six steps, one instruction each:

| Step | Instruction to use |
|---|---|
| Start from the official Python image, `python:3.14` | `FROM` |
| Work in the folder `/app` | `WORKDIR` |
| Copy everything from this folder into the image | `COPY` (from `.` to `.`) |
| Install what's in `requirements.txt` | `RUN pip install -r ...` |
| Write down that the app uses port 8000 | `EXPOSE` |
| Say what to run when a container starts | `CMD ["program", "argument"]` |

<details><summary>💡 Hint: what does the shape look like?</summary>

For a made-up Node app it would be:

```dockerfile
FROM node:24
WORKDIR /srv
COPY . .
RUN npm install
EXPOSE 3000
CMD ["node", "server.js"]
```
</details>

## 2.3 Build it

```bash
docker build -t board:v1 app
docker images board
```

`-t` is the image's name and tag. The last word, `app`, is the **build context**: the folder sent to the builder. `COPY` can only see files in there.

Run the build a second time. Why was it so quick?

## 2.4 Run it

```bash
docker run -d --name board -p 8000:8000 board:v1
docker ps
curl http://localhost:8000/health
```

🔮 **Predict first:** the container is running, the port is published. Will this work?

It doesn't. Don't change anything yet. Find out why:

```bash
docker logs board
```

<details><summary>💡 Hint 1</summary>

Look at the address in the log line. Who can reach that address?
</details>

<details><summary>💡 Hint 2</summary>

Every container has its **own** `127.0.0.1`. An app that listens there only accepts visitors from inside its own container, and Docker's port mapping knocks from outside. The app needs to listen on all addresses: `0.0.0.0`. The table in `app/README.md` says which variable controls that.
</details>

<details><summary>💡 Hint 3</summary>

In a Dockerfile, `ENV NAME=value` sets an environment variable for every container made from the image.
</details>

After you change the Dockerfile, two things have to happen before you see any difference. A running container never changes by itself:

```bash
docker build -t board:v1 app                              # 1. a new image
docker rm -f board                                        # 2. a new container
docker run -d --name board -p 8000:8000 board:v1
```

Open <http://localhost:8000> in your browser and write something in the captain's log.

## 🏁 Check

```bash
make verify-pack
```

🏅 **Packer**. Leave the container running for Quest 3.

<details><summary>🤔 Think about it</summary>

* `EXPOSE 8000` doesn't open anything. Remove it and the app still works. What is it for, then?
* What's the difference between `RUN` and `CMD`? When does each one happen?
* Your partner has no Python on their laptop. What do they need to run your image?
</details>

➡️ [Quest 3: Trim it](3-trim.md)
