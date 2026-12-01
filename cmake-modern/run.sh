#!/usr/bin/env bash
set -euo pipefail

config=Debug
if [[ ${1:-} == -b ]]; then
    config=${2:?Usage: run.sh [-b CONFIG] [--] [ARG ...]}
    shift 2
fi
if [[ ${1:-} == -- ]]; then shift; fi
path_file="$(dirname -- "$0")/build/run-$config.path"
[[ -f $path_file ]] || { echo "Build $config first." >&2; exit 1; }
IFS= read -r program < "$path_file"
[[ -x $program ]] || { echo "Executable missing: $program" >&2; exit 1; }
exec "$program" "$@"
