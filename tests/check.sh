#!/usr/bin/env bash
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/esp-idf-test.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
pair="$work/input pair"
mkdir "$pair"
printf '%s\n' 'int sample(int);' > "$pair/sample.h"
printf '%s\n' 'int sample(int x) { return x + 1; }' > "$work/sample.c"
"${CC:-cc}" -c "$work/sample.c" -o "$work/sample.o"
"${AR:-ar}" rcs "$pair/libsample.a" "$work/sample.o"

reject() {
    if cmake -S "$here" -B "$work/$1" "-DPAIR:STRING=$2" > "$work/configure.log" 2>&1; then
        echo "unexpected configure success for $1" >&2
        exit 1
    fi
    if ! grep -Fq 'libsample.a' "$work/configure.log" || ! grep -Fq 'sample.h' "$work/configure.log"; then
        cat "$work/configure.log" >&2
        exit 1
    fi
    echo "Rejected $1"
}

# The relative path resolves to a complete pair if the adapter forgets the check.
(cd "$work" && reject relative "input pair")
mv "$pair/sample.h" "$work/"
reject missing-header "$pair"
mv "$work/sample.h" "$pair/"
mv "$pair/libsample.a" "$work/"
reject missing-archive "$pair"
mv "$work/libsample.a" "$pair/"

cmake -S "$here" -B "$work/valid" "-DPAIR:STRING=$pair"
cmake --build "$work/valid"
"$work/valid/consumer"
echo "Adapter linked the sample archive and exposed its header to the component"
