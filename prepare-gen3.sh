#!/bin/sh
set -eu

input=input/gen3.vf
previous=data/gen2.shuffled.bin
fresh=data/gen3.shuffled.bin
mixed=data/gen3-mixed.shuffled.bin

fail() {
    echo "$*" >&2
    exit 1
}

size() {
    stat -c %s "$1"
}

[ -r filter.toml ] && [ -s filter.toml ] || fail "Missing or empty filter.toml"
[ -r "$input" ] && [ -s "$input" ] || fail "Missing or empty $input"
[ -r "$previous" ] && [ "$(size "$previous")" = 4563739552 ] || fail "Expected 142,616,861 Gen2 positions in $previous"
for file in "$fresh" "$mixed" "$fresh.fit" "$mixed.fit"; do
    [ ! -e "$file" ] || fail "Refusing to overwrite $file"
done

work=$(mktemp -d data/.prepare.XXXXXXXX)
trap 'rm -rf "$work"' EXIT
bullet-utils viribinpack splat "$input" "$work/gen3.bin" filter.toml > "$work/splat"
cat "$work/splat"
# The pinned splatter stops on a decode error just as it does at EOF.
if [ "$#" -gt 0 ]; then
    grep -Fxq "Positions = $1" "$work/splat" || fail "Raw count differs from Plyforge ($1)"
fi
bytes=$(size "$work/gen3.bin")
[ "$bytes" -gt 0 ] && [ $((bytes % 32)) = 0 ] || fail "Invalid filtered size: $bytes"
echo "Gen3 retained $((bytes / 32)) positions"
bullet-utils validate --input "$work/gen3.bin" > "$work/validation"
cat "$work/validation"
grep -Fxq 'No invalid positions!' "$work/validation" || fail "Validation failed"
bullet-utils shuffle -i "$work/gen3.bin" -o "$work/fresh" -m 2048
[ "$(size "$work/fresh")" = "$bytes" ] || fail "Shuffle changed position count"
rm "$work/gen3.bin"

bullet-utils interleave "$previous" "$work/fresh" -o "$work/mixed"
total=$((bytes + $(size "$previous")))
[ "$(size "$work/mixed")" = "$total" ] || fail "Interleave changed position count"

for candidate in fresh mixed; do
    echo "Fitting Gen3 $candidate"
    fit-eval-scale "$work/$candidate" --write-fit
    cat "$work/$candidate.fit"
done
ln "$work/fresh" "$fresh"
ln "$work/mixed" "$mixed"
ln "$work/fresh.fit" "$fresh.fit"
ln "$work/mixed.fit" "$mixed.fit"
