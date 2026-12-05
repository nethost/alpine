# nethost/alpine

Alpine Linux base images for `linux/amd64` and `linux/arm64`.

| Tag | Image contents | Upstream support |
| --- | --- | --- |
| [`3.25`](3.25/) | Shell base with Bash, Nano and the Asia/Shanghai timezone | Stable |
| [`3.20`](3.20/) | Same shell base | Historical. Regular support ended 2026-04-01 |
| [`3.18`](3.18/) | Same shell base | Historical. Regular support ended 2025-05-09 |
| [`edge`](edge/) | Rolling base with s6, cron, Zabbix, msmtp, Fluent Bit and Fail2ban | Rolling |

The numbered tags start `/bin/sh`. See [Alpine’s release dates](https://alpinelinux.org/releases/) for their support windows.

Use `edge` for services supervised by s6 and for settings such as `CRON_*` or `ZABBIX_*`. The Zabbix configuration in this checkout accepts passive checks from loopback and disables remote commands by default. [Edge configuration](edge/README.md#configuration)

## Build locally

From the repository root, build the current stable image and open a shell.

```sh
docker build -t nethost/alpine:3.25 ./3.25
docker run --rm -it nethost/alpine:3.25
```

## Pull a published image

Use the full image name and select a published tag. For example, to pull the service image from Docker Hub, run the following command. [Published tags](https://hub.docker.com/r/nethost/alpine/tags)

```sh
docker pull nethost/alpine:edge
```

## Publish a tag

Each version directory has a `build.sh` that builds and pushes its own image for AMD64 and ARM64. With a multi-platform Buildx builder and Docker Hub write access, run the script for the tag you want to publish.

```sh
./3.25/build.sh
```

## License

[MIT](LICENSE)
