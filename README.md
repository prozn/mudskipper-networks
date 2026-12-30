# mudskipper-networks

Training for the [mudskipper](https://github.com/prozn/mudskipper) chess engine's networks, and the networks themselves, published as release assets.

Each network is a `(768 → N)x2 → 1` perspective network with SCReLU, trained with [bullet](https://github.com/jw1912/bullet) pinned to `5d70177680437b7c0ddf958bd4722d95afa78b0c`. `HISTORY.md` records where every network came from.

## Layout

| Path | What it is |
|---|---|
| `src/lib.rs` | The shared architecture, quantisation and schedule, from bullet's `examples/progression/1_simple.rs` |
| `src/bin/<name>.rs` | One config per network, named after its release |
| `examples/fit-eval-scale.rs` | Fits `EVAL_SCALE` to a shuffled data file |
| `filter.toml` | The position filter for `splat` |
| `HISTORY.md` | One row per network |

## Releases

A network's release is named `<generation>-<hidden>[-label]`, for example `pilot-128-wdl75` or `gen1-256`. The name is also the binary's name and bullet's `net_id`. The release asset is the final `quantised.bin` bullet writes, at `checkpoints/<name>-<superbatches>/quantised.bin`. mudskipper names the network it builds with in its `network.txt`.

## Build

On Apple Silicon, use `--features bullet/metal` (see [Train](#train)). On NVIDIA, use `--features cuda` and follow the CUDA setup below. Without a GPU feature bullet uses a mock device and cannot train.

1. Install the [CUDA Toolkit](https://developer.nvidia.com/cuda-toolkit), as recent a version as possible.
2. Set `CUDA_PATH` to the install directory, the one that contains `bin`, `lib` and `include`. bullet's build script panics without it.
3. Build with `cargo build --release --features cuda`.

`cargo build` without the feature still compiles the configs, which is what CI checks.

The data tools need no GPU. Install them from the same bullet commit:

```text
cargo install --locked --git https://github.com/jw1912/bullet --rev 5d70177680437b7c0ddf958bd4722d95afa78b0c bullet-utils
```

## Data

mudskipper's `datagen` command (built with `--features datagen`) writes one viriformat file per thread:

```text
mudskipper datagen <threads> <games-or-0> out/
```

Turn those files into a shuffled bulletformat file. Every step streams or caps its memory, so 100M+ positions fit in 32 GB of RAM. The example is for Generation 1; name the files after the generation being built, so the pilot's output is `data/pilot.shuffled.bin`, the path its configs read:

```text
bullet-utils viribinpack interleave out/*.vf -o data/gen1.vf
bullet-utils viribinpack splat data/gen1.vf data/gen1.bin filter.toml
bullet-utils validate --input data/gen1.bin
bullet-utils shuffle -i data/gen1.bin -o data/gen1.shuffled.bin -m 8192
```

- **`interleave`** streams, so its memory use is constant. It mixes the files a game at a time, and needs at least two of them: with a single file, use it as `data/gen1.vf` directly. On Windows, list the files by hand: `cmd` and PowerShell do not expand `out/*.vf`.
- **`splat`** keeps only the positions that pass `filter.toml`. Watch for two things:
  - **A wrong filter path silently disables filtering.** If the file cannot be read or parsed, `splat` falls back to no filter at all and says nothing. Run it from this repo's root so `filter.toml` resolves.
  - **The "Positions" count it prints ignores the filter.** It counts every move. The number of positions kept is the size of `data/gen1.bin` divided by 32, and it should be well below the printed count.
- **`validate`** checks king squares and pieces, and prints the win/draw/loss split. Read the split before training.
- **`shuffle` is required.** The trainer reads the file front to back and never shuffles, and `splat` writes positions in game order. With `-m 8192` peak RAM stays at or under 8 GiB: smaller files are shuffled in memory, and larger ones in parts that are merged. Free disk space must be twice the size of the `.bin`. The output must not be the input, and `<output>.tmp/` must not already exist.

**Combining generations (optional).** Shuffle each generation's `.bin` on its own as above, then interleave the shuffled files. This `interleave` is the bulletformat one, not `viribinpack interleave`:

```text
bullet-utils interleave data/gen1.shuffled.bin data/gen2.shuffled.bin -o data/gen2-all.shuffled.bin
```

## Fit the eval scale

Each network’s `eval_scale` in `src/bin/<name>.rs` maps the network's output to centipawns. It should be the K at which `sigmoid(score / K)` best predicts the game results in the training data. At that K the score and result halves of the target agree, and the WDL blend leaves the output scale alone. With a K that is too large, a high WDL blend inflates every evaluation. Fit it on the shuffled file before training:

```text
cargo run --release --example fit-eval-scale -- data/pilot.shuffled.bin
```

It reads the score and result of every position and prints the win/draw/loss split. Then it prints the K that minimises bullet's squared-error loss, the log-loss K for comparison, and the loss at a few scales. It takes under a second for 20M positions. An optional second argument leaves out positions whose |score| exceeds it, which shows whether extreme scores move the fit. On the pilot data the fitted K stayed at 143 with any cap.

Use the squared-error K, rounded, as the config’s `eval_scale`. mudskipper's `SCALE` must then be set to the same value, so a change here is also a change to the engine. Refit when the data changes a lot, for example when a new generation's search scores the positions.

## Train

Gen2 uses only the 142,616,861 filtered positions from Gen1 self-play. Put the shuffled file at `data/gen2.shuffled.bin` and skip the optional step that combines generations. The fitted scale is 128. The pilot and Gen1 keep their original scale of 143.

On Apple Silicon, run the following from the repository root.

```sh
cargo run --release --locked --features bullet/metal --bin gen2-256
```

On NVIDIA, replace `bullet/metal` with `cuda`. For other networks, check the dataset path in the chosen config and run its binary. For example, to train the pilot on NVIDIA:

```text
cargo run --release --features cuda --bin pilot-128-wdl75
```

A checkpoint lands in `checkpoints/<name>-<superbatch>/` every 10 superbatches and at the end, and `log.txt` in each one records the loss. bullet has no validation loss, so before an SPRT check that:

- `validate`'s win/draw/loss split looks sensible.
- The loss in `log.txt` falls and flattens as the learning rate decays.
- The scale is right. After training, the binary checks the size of `quantised.bin` and prints its evaluation of a few positions in centipawns. The start position should be near zero, and a queen up should be several hundred centipawns.

Then publish the release, add the network's row to `HISTORY.md`, and fill in its SPRT result once the SPRT finishes.

## CUDA container on TrueNAS

Each training job shares one NVIDIA GPU with host apps such as Plex. Leave GPU
isolation off. The Docker image includes CUDA 12.8 libraries, the trainer and
the pinned version of `bullet-utils`. Only the build needs network access.
The NAS needs Docker Compose and a working NVIDIA container runtime.

### Storage and transfer

Create a dataset such as `/mnt/NVME/mudskipper-training` in the TrueNAS UI.
Give your shell account write access. For Gen2, allow 20 GiB free for the source,
temporary shuffle files and checkpoints, plus space on the Docker pool for
the image and build cache. An SSD mirror also works.

In the NAS shell, use the dataset path you created. The commands below run
the jobs as your shell account. Compose defaults to UID and GID 568 if you
omit those settings.

```sh
cd /mnt/NVME/mudskipper-training
mkdir -p input data checkpoints
git clone https://github.com/prozn/mudskipper-networks.git
cd mudskipper-networks
printf 'TRAIN_ROOT=%s\nTRAIN_UID=%s\nTRAIN_GID=%s\n' "$(dirname "$PWD")" "$(id -u)" "$(id -g)" > .env
sudo docker compose build trainer
```

### Gen4 on an existing TrueNAS installation

For [Mudskipper #163](https://github.com/prozn/mudskipper/issues/163), download
[Plyforge run 3](https://plyforge.quickmind.co.uk/datagen/3) while signed in
and archive it as `input/gen4.vf` under the existing training root. Keep the
fresh Gen3 shuffle. The mixed Gen3 shuffle includes Gen2 and is excluded.
Allow about 80 GiB free after copying the inputs, plus Docker build space.
Keep the existing `.env`. Python runs inside the image.

```zsh
cd /mnt/NVME/mudskipper-training/mudskipper-networks
git pull --ff-only
stat -c '%n %s' ../input/gen4.vf ../data/gen3.shuffled.bin
sha256sum ../input/gen4.vf
df -h ../data
sudo docker compose build trainer
```

Compare the checksum with your original download. Expect 4,247,427,336
bytes for the archive and 10,126,557,760 bytes for Gen3. Run preparation
once. Keep the log for the split counts, retention, W/D/L and fitted scales.

```zsh
set -o pipefail
sudo docker compose run --rm -T prepare prepare-gen4.py 2>&1 | tee ../gen4-prepare.log
```

Preparation checks the run totals and reserves approximately 1% of whole
games before filtering. The split is reproducible from the archive using
the method in [HISTORY.md](HISTORY.md). Both splits must pass validation.
Only the training split is shuffled and used for fitting. Keep these files:

- `data/gen4-validation.bin` for comparing both exports on the same positions.
- `data/gen4.shuffled.bin` and its `.fit` for fresh training and future use.
- `data/gen4-mixed.shuffled.bin` and its `.fit` for mixed training.

Existing outputs block preparation. After a successful run check both plans.
The mixed count must exceed fresh by exactly 316,454,930 positions.

```zsh
sudo docker compose run --rm -T trainer gen4-512 --plan
sudo docker compose run --rm -T trainer gen4-512-mixed --plan
nvidia-smi --query-gpu=name,memory.total,memory.used,memory.free --format=csv
```

Run one trainer at a time. Start with fresh, then repeat the block with
`trainer=gen4-512-mixed` after checking the first run.

```zsh
trainer=gen4-512
job="mudskipper-${trainer}-$(date +%Y%m%d-%H%M%S)"
if sudo docker compose run -d --name "$job" trainer "$trainer"; then
  sudo docker logs -f "$job" 2>&1 | tee "../${job}.log"
  result=$(sudo docker wait "$job")
  printf 'Trainer exit code %s\n' "$result"
  if [[ "$result" == 0 ]]; then
    stat -c '%n %s' "../checkpoints/${trainer}-40/quantised.bin"
  fi
fi
```

Require exit code 0, falling loss and a 789,568-byte export. Both runs
use the Gen3 512 recipe with independent scales and 40 superbatches.
Record each plan and runtime. Use the matching fitted scale for each
engine build. Held-out scoring and engine verification are separate
from training.

### Gen3 on an existing TrueNAS installation

From the updated NAS checkout with the existing `.env`, check the transfer
checksum against the source and keep the original Gen2 shuffle (4,563,739,552
bytes). Allow about 40 GiB free after copying the inputs for preparation and
checkpoints, plus Docker build space. Actual usage depends on retention.

```sh
cd /mnt/NVME/mudskipper-training/mudskipper-networks
sha256sum ../input/gen3.vf
stat -c %s ../data/gen2.shuffled.bin
df -h ../data
sudo docker compose build trainer
```

Use the actual raw position count reported by Plyforge, without commas.
This catches early termination of the decoder. If unavailable, omit the
argument and verify the logged games and positions before training.
The default Compose commands still target Gen2.

```sh
printf 'Plyforge raw positions: '
read -r positions
sudo docker compose run --rm -T prepare prepare-gen3.sh "${positions:?}" > ../gen3-prepare.log 2>&1
cat ../gen3-prepare.log
```

Preparation applies `filter.toml`, validates the retained positions and
shuffles them with a 2 GiB buffer. It interleaves the complete Gen2 shuffle
with that fresh shuffle and verifies the combined count. Each output has
a companion `.bin.fit` containing its position count and rounded squared-error
scale. Keep both pairs together and retain the fresh shuffle for Gen4.
Existing outputs are protected. Record the counts, side-to-move WDL splits
and fits from the log, then check both schedules without starting training.

```sh
sudo docker compose run --rm trainer gen3-256 --plan
sudo docker compose run --rm trainer gen3-256-mixed --plan
```

Both candidates start from scratch with Gen2's architecture and optimiser,
WDL weight 0.40 and 40 superbatches. Each superbatch has the position count
divided by 16,384 and rounded to the nearest batch. Record both update
budgets since mixed gets more updates. Run one job at a time.

```sh
sudo docker compose run -d --name mudskipper-gen3 trainer gen3-256
sudo docker logs -f mudskipper-gen3
sudo docker wait mudskipper-gen3
```

Check for exit code 0 and inspect loss and evaluations before starting mixed.

```sh
sudo docker compose run -d --name mudskipper-gen3-mixed trainer gen3-256-mixed
sudo docker logs -f mudskipper-gen3-mixed
sudo docker wait mudskipper-gen3-mixed
stat -c '%n %s' ../checkpoints/gen3-256{,-mixed}-40/quantised.bin
```

Each export should be 394,816 bytes. Use the corresponding fitted scale
for each engine build. Check quantised evaluations in Mudskipper before
the head-to-head SPRT. The trainer prints floating-point evaluations.

### Train Gen3 at width 512 on TrueNAS

Reuse the two Gen3 shuffles and their adjacent `.fit` files from the 256
runs. Skip preparation. From the updated checkout with the existing `.env`,
build the image and verify the plans in Zsh. The plans check the input
sizes and checkpoint mount without allocating the training network.

```zsh
cd /mnt/NVME/mudskipper-training/mudskipper-networks
sudo docker compose build trainer
sudo docker compose run --rm -T trainer gen3-512 --plan
sudo docker compose run --rm -T trainer gen3-512-mixed --plan
nvidia-smi --query-gpu=name,memory.total,memory.used,memory.free --format=csv
```

| Trainer | Shuffle in `data/` | Positions | Scale | Batches per superbatch | Updates |
|---|---|---:|---:|---:|---:|
| `gen3-512` | `gen3.shuffled.bin` | 316,454,930 | 141 | 19,315 | 772,600 |
| `gen3-512-mixed` | `gen3-mixed.shuffled.bin` | 459,071,791 | 137 | 28,020 | 1,120,800 |

Both widths use dual-perspective Chess768, SCReLU, AdamW, QA 255, QB 64,
WDL weight 0.40 and cosine decay from 0.001 to 0.00000243. Each run starts
from scratch with 40 superbatches of 16,384-position batches and saves
every 10 superbatches. Existing checkpoints for that trainer block a restart.

For a full run, choose **one** assignment below and run the shared block.
Check free GPU memory first and keep other training jobs off the GPU.

```zsh
trainer=gen3-512
```

For mixed data instead, use

```zsh
trainer=gen3-512-mixed
```

```zsh
job="mudskipper-${trainer:?}-$(date +%Y%m%d-%H%M%S)"
if sudo docker compose run -d --name "$job" trainer "$trainer"; then
  sudo docker logs -f "$job" 2>&1 | tee "../${job}.log"
  result=$(sudo docker wait "$job")
  printf 'Trainer exit code %s\n' "$result"
  if [[ "$result" == 0 ]]; then
    stat -c '%n %s' "../checkpoints/${trainer}-40/quantised.bin"
  fi
fi
```

In a second terminal, sample GPU memory during startup and training.
Stop sampling with Ctrl-C. If memory runs out, inspect the trainer log
and free GPU memory before retrying.

```zsh
nvidia-smi --query-gpu=timestamp,memory.used,memory.free --format=csv -l 2
```

Require a zero exit code from `docker wait` and a 789,568-byte export
(394,816 bytes for width 256). Inspect the captured loss and evaluations
before using the network with its fitted scale.

### Gen2 transfer

On the Mac, from the repository root, substitute the NAS address and account
below. You can also copy the file via SMB. Compare the Mac checksum with
`sha256sum ../input/gen2.vf` from the NAS checkout before preparing data.

```sh
shasum -a 256 data/gen2.vf
scp data/gen2.vf admin@NAS_IP:/mnt/NVME/mudskipper-training/input/gen2.vf
```

### Prepare and train Gen2

Run the remaining commands from the NAS checkout. Preparation reads the
single Plyforge file, applies the bundled filter, validates the records,
checks for 142,616,861 positions and shuffles with a 2 GiB buffer budget.
It removes temporary files on normal exit and refuses to replace existing
output. A fresh shuffle changes the order relative to the Mac. If you already
copied the Mac's shuffled file to `data/gen2.shuffled.bin` under the dataset,
skip preparation.

```sh
sudo docker compose run --rm prepare
```

Check for `No invalid positions!` and `Ready for training`. The shuffled file
should occupy 4,563,739,552 bytes. Training mounts the data read-only and
checks write access to the checkpoint directory.

For the full 40-superbatch run, use a fresh checkpoint directory. Training
starts from scratch and can overwrite existing Gen2 checkpoints. The explicit
`gen2-256` command selects the full schedule. The job runs detached with
automatic restart disabled. Ctrl-C while following the logs leaves it running.

```sh
sudo docker compose run -d --name mudskipper-gen2 trainer gen2-256
sudo docker logs -f mudskipper-gen2
```

Confirm the GPU name and 8,705 batches per superbatch. Check `nvidia-smi`
if Plex is transcoding. The jobs share GPU memory and can affect each other.
Checkpoints land every ten superbatches. On completion, check for exit code
zero and a 394,816-byte network.

```sh
sudo docker wait mudskipper-gen2
stat -c %s ../checkpoints/gen2-256-40/quantised.bin
```

After saving any logs you want, `sudo docker rm mudskipper-gen2` removes the
stopped container and leaves the mounted checkpoints in place.

For a short test instead, `sudo docker compose run --rm trainer` defaults to
`gen2-256 --benchmark` (two superbatches of 512 batches). It writes to
`checkpoints/gen2-256-benchmark-2/`. Do not release this test network.
