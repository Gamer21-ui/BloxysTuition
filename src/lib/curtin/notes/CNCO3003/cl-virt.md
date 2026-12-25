Clouds are built on **virtualisation** (see the Computing Topics notes for VMs and containers in depth).

## Docker in practice

A **Dockerfile** is a recipe for an image:

~~~
FROM alpine:3.20
RUN apk add --no-cache build-base
WORKDIR /app
COPY hello.c .
RUN gcc -Wall -ansi -pedantic -O2 -o hello hello.c
CMD ["./hello"]
~~~

- `docker build -t hello .` builds the image (each line is a cached **layer**).
- `docker run --rm hello` starts a container from it.
- **Multi-stage builds** compile in one big image and copy just the binary into a tiny one, so the final image is a few MB.

(On Bazzite, `podman` takes the same commands.)

## Images, containers, registries

- **Image**: the read-only template.
- **Container**: a running instance of an image.
- **Registry**: where images are stored and shared (Docker Hub, GitHub Container Registry).

## Many containers: compose and orchestration

- **Docker Compose**: a YAML file describing several containers that work together (web app + database), started with one command.
- **Kubernetes**: runs containers across many machines, restarts failed ones, scales them, rolls out updates. Big organisations use it; it's a lot of machinery for a small site.

## Why containers suit the cloud

The same image runs on your laptop, in testing and in production, so "it works on my machine" goes away. They start fast, so scaling out is quick.

## Check yourself

1. What's the difference between an image and a container?
2. Why use a multi-stage build?
3. When is Kubernetes overkill?
