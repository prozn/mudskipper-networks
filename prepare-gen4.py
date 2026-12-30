#!/usr/bin/python3 -u
"""Prepare Plyforge run 3 inside the Compose prepare service."""

import hashlib
import mmap
from pathlib import Path
import subprocess
import tempfile

SOURCE = Path("input/gen4.vf")
PREVIOUS = Path("data/gen3.shuffled.bin")
GAMES = 6_775_250
POSITIONS = 1_000_879_584
GEN3 = 316_454_930
SEED = b"mudskipper-163"


def require(condition, message):
    if not condition:
        raise SystemExit(message)


def split(source, train, validation):
    games = [0, 0]
    raw = [0, 0]
    with mmap.mmap(source.fileno(), 0, access=mmap.ACCESS_READ) as data:
        start = 0
        while start < len(data):
            # A 32-byte header precedes four-byte move/score pairs. Only an
            # aligned all-zero record ends a game. Scores may themselves be zero.
            moves = start + 32
            end = data.find(b"\0" * 4, moves)
            while end >= 0 and end % 4:
                end = data.find(b"\0" * 4, (end + 3) // 4 * 4)
            require(end > moves, f"Empty or truncated game at byte {start}")
            game = data[start:end + 4]
            digest = hashlib.blake2b(game, key=SEED, digest_size=8).digest()
            held_out = int.from_bytes(digest, "big") % 100 == 0
            (validation if held_out else train).write(game)
            games[held_out] += 1
            raw[held_out] += (end - moves) // 4
            start = end + 4
    for label, count, positions in zip(("train", "validation"), games, raw):
        print(f"{label}: {count} games, {positions} raw positions")
    require(sum(games) == GAMES and sum(raw) == POSITIONS and min(raw),
            "Split counts differ from Plyforge or a split is empty")
    return raw


def checked_output(*args):
    output = subprocess.check_output(args, text=True)
    print(output, end="")
    return output.splitlines()


def splat(source, output, raw):
    lines = checked_output("bullet-utils", "viribinpack", "splat", source,
                           output, "filter.toml")
    # The pinned decoder treats a decode error like EOF.
    require(f"Positions = {raw}" in lines, f"Incomplete decode of {source}")
    count, remainder = divmod(output.stat().st_size, 32)
    require(count and not remainder, f"Invalid filtered size for {output}")
    print(f"{output.name}: retained {count} positions ({count/raw:.2%})")
    lines = checked_output("bullet-utils", "validate", "--input", output)
    require("No invalid positions!" in lines, f"Invalid positions in {output}")
    return count


def prepare(work):
    require(SOURCE.stat().st_size == 36 * GAMES + 4 * POSITIONS,
            "Expected Plyforge run 3 in input/gen4.vf")
    require(PREVIOUS.stat().st_size == GEN3 * 32,
            f"Expected {GEN3} fresh Gen3 positions in {PREVIOUS}")
    require(Path("filter.toml").stat().st_size, "Empty filter.toml")
    fresh = work / "gen4.shuffled.bin"
    mixed = work / "gen4-mixed.shuffled.bin"
    validation = work / "gen4-validation.bin"
    outputs = [fresh, mixed, validation, fresh.with_suffix(".bin.fit"),
               mixed.with_suffix(".bin.fit")]
    for path in outputs:
        dest = Path("data") / path.name
        require(not dest.exists(), f"Refusing to overwrite {dest}")

    train_vf = work / "train.vf"
    valid_vf = work / "validation.vf"
    with SOURCE.open("rb") as source, train_vf.open("xb") as train, valid_vf.open("xb") as valid:
        train_raw, valid_raw = split(source, train, valid)
    splat(valid_vf, validation, valid_raw)
    filtered = work / "train.bin"
    count = splat(train_vf, filtered, train_raw)
    train_vf.unlink()
    valid_vf.unlink()

    subprocess.run(["bullet-utils", "shuffle", "-i", filtered, "-o", fresh,
                    "-m", "2048"], check=True)
    require(fresh.stat().st_size == count * 32, "Shuffle changed position count")
    filtered.unlink()
    subprocess.run(["bullet-utils", "interleave", PREVIOUS, fresh, "-o", mixed],
                   check=True)
    require(mixed.stat().st_size == (count + GEN3) * 32,
            "Interleave changed position count")
    for path in (fresh, mixed):
        print(f"Fitting {path.name}")
        subprocess.run(["fit-eval-scale", path, "--write-fit"], check=True)
        print(path.with_suffix(".bin.fit").read_text().strip())
    for path in outputs:
        (Path("data") / path.name).hardlink_to(path)


if __name__ == "__main__":
    with tempfile.TemporaryDirectory(dir="data", prefix=".prepare-gen4-") as tmp:
        prepare(Path(tmp))
