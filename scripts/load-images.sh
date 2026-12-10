#!/usr/bin/env bash
# Pulls every image in images.txt and loads it into a minikube cluster.
#
# Usage, from the root of the repository:
#   ./scripts/load-images.sh <profile> [image ...]
#
# <profile> is the minikube profile (cluster name): lab in sessions 04 to 07,
# the Terraform cluster name (app-dev, app-staging) in sessions 08 to 10.
# With extra arguments, it loads those images too, for example the images you
# built yourself: ./scripts/load-images.sh lab vote:1.0 result:1.0 worker:1.0
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "usage: $0 <profile> [image ...]" >&2
  exit 1
fi
profile="$1"
shift

root="$(cd "$(dirname "$0")/.." && pwd)"
mapfile -t listed < <(grep -v -e '^\s*#' -e '^\s*$' "$root/images.txt")

for image in "${listed[@]}"; do
  if ! docker image inspect "$image" >/dev/null 2>&1; then
    echo "pulling $image"
    docker pull --quiet "$image"
  fi
done

for image in "${listed[@]}" "$@"; do
  echo "loading $image into $profile"
  minikube -p "$profile" image load "$image"
done

echo "done. Images in the cluster:"
minikube -p "$profile" image ls | sort
