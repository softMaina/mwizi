#!/bin/sh
# Run each SceneTree in its own process. Godot can exit zero after an assertion.
set -eu
cd "$(dirname "$0")/.."
engine=$(command -v "${GODOT:-godot}") || { echo 'Set GODOT to the Godot executable.' >&2; exit 1; }
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export HOME="$work" XDG_DATA_HOME="$work/data" XDG_CONFIG_HOME="$work/config" XDG_CACHE_HOME="$work/cache"

if ! "$engine" --headless --import > "$work/import.log" 2>&1 || grep -q 'SCRIPT ERROR:' "$work/import.log"; then
    cat "$work/import.log" >&2
    exit 1
fi

failed=0
for test in tests/*.gd; do
    log="$work/$(basename "$test").log"
    if ! "$engine" --headless --script "$test" --quit-after 500 > "$log" 2>&1 ||
        grep -Eq 'SCRIPT ERROR:|Assertion failed|Parse Error' "$log" ||
        ! grep -Eq '^PASS:' "$log"; then
        echo "Failed $test" >&2
        cat "$log" >&2
        failed=1
    else
        grep -E '^PASS:' "$log"
    fi
done
exit "$failed"
