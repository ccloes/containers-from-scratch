# Concepts

## Image, container, volume

| | What it is | How long it lives |
|---|---|---|
| **Image** | A packed filesystem plus instructions for starting it. Read-only | Until you delete it. Can be copied to other machines |
| **Container** | A running process, started from an image, with walls around it and a thin writable layer on top | Short. Every update replaces it |
| **Volume** | A folder Docker manages, outside any container | Until you delete it on purpose |

## A container is a process, not a small computer

A virtual machine brings its own operating system kernel. A container uses the host's. Linux gives the process its own view of the process list, the network and the filesystem (*namespaces*) and can limit its memory and CPU (*cgroups*).

That's why containers start fast, why an app's process is number 1 inside its container, and why **the container stops the moment that process ends**. A container that "exits at once" is a program that ended at once.

It's also why containers are a weaker wall than virtual machines, and why you don't run them as root.

On macOS and Windows there is no Linux kernel to share, so Docker quietly runs one small Linux virtual machine for all your containers.

## Layers

Each instruction in a Dockerfile that changes files adds a **layer**. Two consequences:

* **Caching:** if an instruction and its input haven't changed, Docker reuses the layer. As soon as one has changed, every layer after it is rebuilt. So put what rarely changes first (dependencies) and what often changes last (your code).
* **Nothing is ever really deleted:** a later layer can hide a file from an earlier one, but the file is still in the image. Secrets must never get in at all.

## Ports and addresses

Each container has its own network, with its own `127.0.0.1`.

* `127.0.0.1` inside a container means *this container*. An app that listens there can't be reached from outside, not even with `-p`.
* `0.0.0.0` means *every address this container has*. That's what an app in a container should listen on.
* `-p 8000:8000` publishes a port: `laptop:container`. By default it's open on all of your laptop's addresses, so others on the same Wi-Fi may reach it. `-p 127.0.0.1:8000:8000` keeps it to yourself.
* `EXPOSE` is a note to the reader. It publishes nothing, and it can be wrong.

On a Compose network, containers reach each other by **service name** and the container's own port, published or not.

## Started is not ready

A container is *running* as soon as its process exists. A database may need seconds more before it accepts connections. A **healthcheck** tells Docker how to ask "are you ready?", and `depends_on` with `condition: service_healthy` makes others wait for a yes.

That covers starting up. Later failures are the app's job: it should cope when the database goes away for a moment. Our status board answers `503` and recovers by itself.
