#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 2 || ! $2 =~ ^[a-zA-Z0-9][a-zA-Z0-9_.-]{0,63}$ ]]; then
  echo 'Usage: bash scripts/publish.sh <registry/repository> <release-version>' >&2
  exit 2
fi

lab_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
repository=$1
version=$2
tag="$repository:$version"

revision=$(git -C "$lab_dir" rev-parse --short HEAD 2>/dev/null || printf 'local')
docker build --build-arg "RELEASE_VERSION=$version" --build-arg "GIT_REVISION=$revision" \
  --tag "$tag" "$lab_dir/backend" >&2
push_output=$(docker push "$tag")
printf '%s\n' "$push_output" >&2

if [[ ! $push_output =~ digest:[[:space:]]+(sha256:[0-9a-f]{64}) ]]; then
  echo "Could not read a registry digest for $tag" >&2
  exit 1
fi

printf '%s@%s\n' "$repository" "${BASH_REMATCH[1]}"
