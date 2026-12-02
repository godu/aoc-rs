#!/usr/bin/env bash
# Usage: scripts/aoc.sh <fetch|read> <year> <day>
#        scripts/aoc.sh <fetch|read> y2025/src/bin/day02.rs
set -euo pipefail

usage() {
  echo "usage: $0 <fetch|read> <year> <day> | $0 <fetch|read> <path/to/yYYYY/src/bin/dayNN.rs>" >&2
  exit 2
}

[[ $# -ge 2 ]] || usage
action=$1
shift

if [[ $# -eq 1 && $1 =~ y([0-9]{4})/src/bin/day([0-9]{2})\.rs$ ]]; then
  year=${BASH_REMATCH[1]}
  day=${BASH_REMATCH[2]}
elif [[ $# -eq 2 ]]; then
  year=$1
  day=$2
else
  usage
fi
day=$((10#$day))

case $action in
  fetch)
    root=$(cd "$(dirname "$0")/.." && pwd)
    file="$root/inputs/$year/$(printf 'day%02d.txt' "$day")"
    if [[ -s $file ]]; then
      echo "already downloaded: ${file#"$root"/}"
      exit 0
    fi
    mkdir -p "$(dirname "$file")"
    aoc download --year "$year" --day "$day" --input-only --input-file "$file" --quiet
    echo "saved: ${file#"$root"/}"
    ;;
  read)
    aoc read --year "$year" --day "$day"
    ;;
  *)
    usage
    ;;
esac
