#!/usr/bin/env bash
# Usage: scripts/anneal/verify.sh <request.json> [extra `cargo anneal verify` args...]
set -euo pipefail

ANNEAL_VERSION=0.2.0-alpha.16
root=$(cd "$(dirname "$0")/../.." && pwd)
req=${1:?usage: $0 <request.json> [cargo anneal verify args...]}
shift

if [[ "$(uname -s)" == Linux && "$(uname -m)" == x86_64 ]] && command -v cargo-anneal >/dev/null; then
  extra=()
  if [[ -n "${ANNEAL_ARTIFACTS:-}" ]]; then
    mkdir -p "$ANNEAL_ARTIFACTS"
    extra=(--artifacts "$ANNEAL_ARTIFACTS/$(basename "$req" .json)")
  fi
  cd "$root/$(dirname "$req")"
  exec cargo anneal verify --request "$(basename "$req")" "${extra[@]}" "$@"
fi

# anneal rejects Rosetta and its pinned rustc crashes under QEMU: this path only works on x86_64 hosts.
image="aoe-anneal:$ANNEAL_VERSION"
docker image inspect "$image" >/dev/null 2>&1 ||
  docker build --platform linux/amd64 --build-arg "ANNEAL_VERSION=$ANNEAL_VERSION" -t "$image" "$root/scripts/anneal"

exec docker run --rm --platform linux/amd64 -v "$root:/work" -w /work \
  "$image" scripts/anneal/verify.sh "$req" "$@"
