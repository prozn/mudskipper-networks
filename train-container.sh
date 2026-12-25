#!/bin/sh
set -eu

if [ "$1" = gen2-256 ]; then
    file=data/gen2.shuffled.bin
    if [ ! -r "$file" ] || [ "$(stat -c %s "$file")" != 4563739552 ]; then
        echo "Expected a readable $file with 142,616,861 positions (4,563,739,552 bytes)" >&2
        exit 1
    fi
fi
if [ "$1" = gen2-256 ] || [ "$1" = gen3-256 ] || [ "$1" = gen3-256-mixed ]; then
    probe=$(mktemp checkpoints/.write-test.XXXXXXXX)
    rm "$probe"
fi
exec "$@"
