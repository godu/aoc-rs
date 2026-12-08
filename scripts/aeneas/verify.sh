#!/usr/bin/env bash
# Usage: scripts/aeneas/verify.sh [--update]
#   Regenerates LLBC (Charon) and Lean (Aeneas) from y2015/verify/day01, fails on drift
#   against the committed Lean, then builds the Lean proofs. --update rewrites the committed
#   generated Lean instead of failing. Runs itself inside the scripts/aeneas Docker image.
#   Env: AENEAS_IMAGE (image tag), AENEAS_CACHE (host cache dir), AENEAS_SKIP_BUILD=1 (reuse image).
set -euo pipefail

root=$(cd "$(dirname "$0")/../.." && pwd)
kernel=y2015/verify/day01
generated=Y2015Day01.lean

if [[ -z ${AENEAS_IN_DOCKER:-} ]]; then
  image=${AENEAS_IMAGE:-aoe-aeneas:local}
  cache=${AENEAS_CACHE:-$root/target/aeneas-cache}
  mkdir -p "$cache"
  if [[ -z ${AENEAS_SKIP_BUILD:-} ]]; then
    docker build -t "$image" "$root/scripts/aeneas"
  fi
  exec docker run --rm \
    --user "$(id -u):$(id -g)" \
    -e AENEAS_IN_DOCKER=1 -e HOME=/cache -e CI \
    -v "$root":/work -v "$cache":/cache \
    -w /work "$image" scripts/aeneas/verify.sh "$@"
fi

update=0
[[ ${1:-} == --update ]] && update=1

out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT

echo "==> charon"
(cd "$kernel" && CARGO_TARGET_DIR=/cache/cargo-target charon cargo --preset=aeneas --dest-file "$out/y2015_day01.llbc")

echo "==> aeneas"
aeneas -backend lean -no-progress-bar -dest "$out/lean" "$out/y2015_day01.llbc"

echo "==> drift check"
if [[ $update == 1 ]]; then
  cp "$out/lean/$generated" "$kernel/lean/$generated"
elif ! diff -u "$kernel/lean/$generated" "$out/lean/$generated"; then
  echo "error: $kernel/lean/$generated is stale; rerun with --update" >&2
  exit 1
fi

echo "==> lean"
cd "$kernel/lean"
lake exe cache get
lake build
