#!/bin/sh
set -eu

input=input/gen2.vf
output=data/gen2.shuffled.bin
if [ ! -s "$input" ] || [ ! -r "$input" ]; then
    echo "Missing or unreadable $input" >&2
    exit 1
fi
if [ -e "$output" ]; then
    echo "Refusing to overwrite $output" >&2
    exit 1
fi

work=$(mktemp -d data/.prepare.XXXXXXXX)
trap 'rm -rf "$work"' EXIT
bullet-utils viribinpack splat "$input" "$work/gen2.bin" /training/filter.toml
bullet-utils validate --input "$work/gen2.bin" > "$work/validation"
cat "$work/validation"
grep -Fxq 'No invalid positions!' "$work/validation" || exit 1
if [ "$(stat -c %s "$work/gen2.bin")" != 4563739552 ]; then
    echo "Expected 142,616,861 filtered positions. Check the source file and filter." >&2
    exit 1
fi
bullet-utils shuffle -i "$work/gen2.bin" -o "$work/shuffled.bin" -m 2048
test "$(stat -c %s "$work/shuffled.bin")" = 4563739552
ln "$work/shuffled.bin" "$output"
echo "Ready for training: $output"
