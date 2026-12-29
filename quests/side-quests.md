# 🧭 Side quests

Optional, in any order. No badges, just useful.

## 🚀 Run your image on your EC2 server

This joins today's lab to [EC2 from Scratch](https://github.com/ccloes/ec2-from-scratch). You need its Linux server running (`make tf-up`) and your lab keys still valid.

Your laptop and the server may have different processors. An image built on an Apple Silicon Mac fails on the lab's `t3.micro` with `exec format error`, so build for the server's kind explicitly:

```bash
docker build --platform linux/amd64 -t board:ec2 app
docker save board:ec2 | gzip > out/board-ec2.tar.gz
```

From a terminal on your own laptop (not the dev container), copy `out/board-ec2.tar.gz` to the server with `scp` (`make info-tf` in the EC2 lab shows its address, and the key is in that repo's `.keys/`). Then, on the server:

```bash
sudo dnf install -y docker && sudo systemctl start docker
sudo docker load -i board-ec2.tar.gz
sudo systemctl stop nginx                  # the EC2 lab's web page already uses port 80
sudo docker run -d --name board -p 80:8000 -v board-data:/data board:ec2
```

Open `http://<server-ip>`. Why port 80 and not 8000? (Which ports does the lab's security group let in?) When you're done, `make destroy-all` in the EC2 lab.

## 🔍 Read somebody else's Dockerfile

Pick an image you use at work or at home and find its Dockerfile. Who is `USER`? What is copied last? Is there a `HEALTHCHECK`? What would you change?

## 🩺 Give your own image a pulse

Add a `HEALTHCHECK` to `app/Dockerfile` that asks `/health`. The slim image has no `curl`, but it does have Python. Then break something on purpose and watch `docker ps`.

## 🪟 See your code changes without rebuilding

Mount your code over the copy in the image with a **bind mount**: `-v "$PWD/app:/app"`. Edit `settings.py`, then `docker restart board`. When is this handy, and why would you never do it in production?

## 🧱 Build a container without Docker

On a Linux machine or in WSL2 (the dev container isn't allowed to do this):

```bash
sudo unshare --pid --fork --mount-proc bash
ps aux        # where did everybody go?
exit
```

That's one of the walls from Quest 1, straight from the Linux kernel. Docker combines several of these (`man namespaces`) with resource limits (`man cgroups`) and an image.
