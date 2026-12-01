#!/usr/bin/env bash
set -euo pipefail

config=Debug
configure=()
jobs=()
target=()
usage() { echo "Usage: build.sh [-b CONFIG] [-s STANDARD] [-j JOBS] [-t TARGET]"; }

while getopts 'b:s:j:t:h' opt; do
    case "$opt" in
        b) config=$OPTARG ;;
        s) configure+=("-DCMAKE_CXX_STANDARD=$OPTARG") ;;
        j) [[ $OPTARG =~ ^[1-9][0-9]*$ ]] || { echo "Invalid job count: $OPTARG" >&2; exit 2; }
           jobs=("$OPTARG") ;;
        t) target=(--target "$OPTARG") ;;
        h) usage; exit 0 ;;
        *) usage >&2; exit 2 ;;
    esac
done
shift $((OPTIND - 1))
(( $# == 0 )) || { usage >&2; exit 2; }
case "$config" in
    Debug|Release|RelWithDebInfo|MinSizeRel) ;;
    *) echo "Invalid configuration: $config" >&2; exit 2 ;;
esac

cd -- "$(dirname -- "$0")"
cmake -S . -B build "-DCMAKE_BUILD_TYPE=$config" -DCMAKE_EXPORT_COMPILE_COMMANDS=ON "${configure[@]}"
cmake --build build --config "$config" --parallel "${jobs[@]}" "${target[@]}"
