#!/usr/bin/env bash
set -euo pipefail
cli=$(realpath "$2")
src=$(realpath "$3")
data=$(realpath "$4")
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work"

case $1 in
    roundtrip)
        for input in "$data"/{alice29,asyoulik,lcet10,plrabn12}.txt \
                     "$src"/c/{enc/encode.c,common/dictionary.h,dec/decode.c}; do
            for quality in 1 6 9 11; do
                cmake -DBROTLI_CLI="$cli" -DINPUT="$input" -DQUALITY="$quality" \
                    -DOUTPUT="$work/output" -P "$src/tests/run-roundtrip-test.cmake"
            done
        done
        ;;
    compatibility)
        for input in "$data"/*.compressed*; do
            cmake -DBROTLI_CLI="$cli" -DINPUT="$input" -P "$src/tests/run-compatibility-test.cmake"
        done
        ;;
    *) exit 2 ;;
esac
