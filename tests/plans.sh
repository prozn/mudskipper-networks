#!/bin/sh
# Exercise the real entrypoint and binaries without a GPU or training records.
set -eu
export PATH="$PWD/target/debug:$PATH"
entrypoint="$PWD/train-container.sh"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work"
mkdir data checkpoints
truncate -s $((316454930 * 32)) data/gen3.shuffled.bin
echo '316454930 141' > data/gen3.shuffled.bin.fit
truncate -s $((459071791 * 32)) data/gen3-mixed.shuffled.bin
echo '459071791 137' > data/gen3-mixed.shuffled.bin.fit

check_plan() {
    sh "$entrypoint" "$1" --plan > plan
    grep -Fx "Hidden width $width, expected quantised.bin size $bytes bytes" plan
    grep -Fx "$1: $2" plan
}

for width in 256 512; do
    bytes=394816
    if [ "$width" = 512 ]; then bytes=789568; fi
    check_plan "gen3-$width" "316454930 positions, scale 141, 40 × 19315 batches of 16384, 772600 updates"
    check_plan "gen3-$width-mixed" "459071791 positions, scale 137, 40 × 28020 batches of 16384, 1120800 updates"
done

# Example Gen4 sizes and independent scales for the two plans.
truncate -s $((693000000 * 32)) data/gen4.shuffled.bin
echo '693000000 138' > data/gen4.shuffled.bin.fit
truncate -s $((1009454930 * 32)) data/gen4-mixed.shuffled.bin
echo '1009454930 139' > data/gen4-mixed.shuffled.bin.fit
check_plan gen4-512 "693000000 positions, scale 138, 40 × 42297 batches of 16384, 1691880 updates"
check_plan gen4-512-mixed "1009454930 positions, scale 139, 40 × 61612 batches of 16384, 2464480 updates"

for name in gen3-512 gen3-512-mixed gen4-512 gen4-512-mixed; do
    mkdir "checkpoints/$name-30"
    if sh "$entrypoint" "$name" > log 2>&1; then exit 1; fi
    grep -F "Refusing to overwrite checkpoints/$name-30" log
    mv checkpoints saved
    if sh "$entrypoint" "$name" --plan > log 2>&1; then exit 1; fi
    mv saved checkpoints
done
truncate -s 0 data/gen3.shuffled.bin
if sh "$entrypoint" gen3-512 --plan > log 2>&1; then exit 1; fi
grep -F 'Invalid fit or unexpected size' log
