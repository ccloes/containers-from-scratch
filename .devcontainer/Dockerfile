# The tools for this lab. The Docker engine itself runs next door, see compose.yaml.
FROM docker:29-cli AS docker

FROM ubuntu:24.04
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      bash-completion ca-certificates curl git iproute2 less make nano openssh-client procps python3 sudo vim-tiny \
 && rm -rf /var/lib/apt/lists/*

# The docker command, with Buildx and Compose
COPY --from=docker /usr/local/bin/docker /usr/local/bin/
COPY --from=docker /usr/local/libexec/docker/cli-plugins /usr/local/libexec/docker/cli-plugins

# Ubuntu's image comes with a user called "ubuntu". Replace it with ours, who may use Docker.
RUN userdel --remove ubuntu \
 && groupadd --gid 2375 docker \
 && useradd --create-home --uid 1000 --shell /bin/bash --groups docker student \
 && echo 'student ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/student

ENV DOCKER_HOST=unix:///run/lab/docker.sock
WORKDIR /workspace
