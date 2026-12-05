#!/bin/sh
CDPATH='' cd -- "$(dirname -- "$0")" || exit 1
exec docker buildx bake --push --set "*.platform=linux/arm64/v8,linux/amd64" latest
