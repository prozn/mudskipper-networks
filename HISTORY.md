# Network history

One row per network, added when its release is published. The SPRT column is filled in once its SPRT finishes. **Positions** counts positions kept after filtering (the size of the shuffled file ÷ 32). **Stored/s** is datagen's measured rate of positions written, across all threads. **Kept** is the share of stored positions that survive `filter.toml`. **WDL blend** is the weight of the game result in the training target. **Eval scale** is the config’s `eval_scale`, which mudskipper's `SCALE` must match.

| Name | Generation | Positions | Stored/s | Kept | Hidden | WDL blend | Eval scale | bullet SHA | Config | SPRT |
|---|---|---|---|---|---|---|---|---|---|---|
| `pilot-128` | Pilot | 21,238,495 | 3,580 | 69.1% | 128 | 0.40 | 143 | [`5d70177`](https://github.com/jw1912/bullet/tree/5d70177680437b7c0ddf958bd4722d95afa78b0c) | [`pilot-128-wdl40.rs`](https://github.com/prozn/mudskipper-networks/blob/1db59cb/src/bin/pilot-128-wdl40.rs) at `1db59cb` | +394.88 ± 68.23 against PeSTO (mudskipper 0.12.6), STC 8+0.08 [0, 10], 166 games |
| `pilot-128-wdl75` | Pilot | 21,238,495 | 3,580 | 69.1% | 128 | 0.75 | 143 | [`5d70177`](https://github.com/jw1912/bullet/tree/5d70177680437b7c0ddf958bd4722d95afa78b0c) | [`pilot-128-wdl75.rs`](https://github.com/prozn/mudskipper-networks/blob/1db59cb/src/bin/pilot-128-wdl75.rs) at `1db59cb` | +213.66 ± 48.05 against PeSTO (mudskipper 0.12.6), STC 8+0.08 [0, 10], 210 games |
| `gen1-256` | Generation 1 | 101,469,414 | 3,860 | 69.1% | 256 | 0.40 | 143 | [`5d70177`](https://github.com/jw1912/bullet/tree/5d70177680437b7c0ddf958bd4722d95afa78b0c) | [`gen1-256.rs`](https://github.com/prozn/mudskipper-networks/blob/10531cb/src/bin/gen1-256.rs) at `10531cb` | +155.62 ± 35.62 against `pilot-128` (mudskipper 0.13.0), STC 8+0.08 [0, 10], 238 games |
| `gen2-256` | Generation 2 | 142,616,861 | — | 70.66% | 256 | 0.40 | 128 | [`5d70177`](https://github.com/jw1912/bullet/tree/5d70177680437b7c0ddf958bd4722d95afa78b0c) | [`gen2-256.rs`](https://github.com/prozn/mudskipper-networks/blob/51674ae/src/bin/gen2-256.rs) at `51674ae` | Passed against `gen1-256` at [STC (+169.64 Elo)](https://plyforge.quickmind.co.uk/tests/25) and [LTC (+201.07 Elo)](https://plyforge.quickmind.co.uk/tests/26) |
| [`gen3-256-mixed`](https://github.com/prozn/mudskipper-networks/releases/tag/gen3-256-mixed) | Generation 3 mixed | 459,071,791 | — | 69.94% (fresh) | 256 | 0.40 | 137 | [`5d70177`](https://github.com/jw1912/bullet/tree/5d70177680437b7c0ddf958bd4722d95afa78b0c) | [`gen3-256-mixed.rs`](https://github.com/prozn/mudskipper-networks/blob/ce3188d/src/bin/gen3-256-mixed.rs) at `ce3188d` | Passed against `gen2-256` at [STC (+90.49 Elo)](https://plyforge.quickmind.co.uk/tests/27) and [LTC (+81.08 Elo)](https://plyforge.quickmind.co.uk/tests/28) |
| [`gen3-256`](https://github.com/prozn/mudskipper-networks/releases/tag/gen3-256) | Generation 3 fresh | 316,454,930 | — | 69.94% | 256 | 0.40 | 141 | [`5d70177`](https://github.com/jw1912/bullet/tree/5d70177680437b7c0ddf958bd4722d95afa78b0c) | [`gen3-256.rs`](https://github.com/prozn/mudskipper-networks/blob/ce3188d/src/bin/gen3-256.rs) at `ce3188d` | Failed against `gen3-256-mixed` at [STC (−2.96 Elo)](https://plyforge.quickmind.co.uk/tests/31) |
| [`gen3-512-mixed`](https://github.com/prozn/mudskipper-networks/releases/tag/gen3-512-mixed) | Generation 3 mixed | 459,071,791 | — | 69.94% (fresh) | 512 | 0.40 | 137 | [`5d70177`](https://github.com/jw1912/bullet/tree/5d70177680437b7c0ddf958bd4722d95afa78b0c) | [`gen3-512-mixed.rs`](https://github.com/prozn/mudskipper-networks/blob/965e014/src/bin/gen3-512-mixed.rs) at `965e014` | Passed against `gen3-256-mixed` at [STC (+48.95 Elo)](https://plyforge.quickmind.co.uk/tests/33) and [LTC (+43.86 Elo)](https://plyforge.quickmind.co.uk/tests/34) |
| [`gen4-512`](https://github.com/prozn/mudskipper-networks/releases/tag/gen4-512) | Generation 4 fresh | 708,922,733 | 6,342 | 71.55% | 512 | 0.40 | 110 | [`5d70177`](https://github.com/jw1912/bullet/tree/5d70177680437b7c0ddf958bd4722d95afa78b0c) | [`gen4-512.rs`](https://github.com/prozn/mudskipper-networks/blob/0d72783/src/bin/gen4-512.rs) at `0d72783` | Mixed won [STC (+6.48 Elo)](https://plyforge.quickmind.co.uk/tests/47) |
| [`gen4-512-mixed`](https://github.com/prozn/mudskipper-networks/releases/tag/gen4-512-mixed) | Generation 4 mixed | 1,025,377,663 | 6,342 | 71.55% (fresh) | 512 | 0.40 | 118 | [`5d70177`](https://github.com/jw1912/bullet/tree/5d70177680437b7c0ddf958bd4722d95afa78b0c) | [`gen4-512-mixed.rs`](https://github.com/prozn/mudskipper-networks/blob/0d72783/src/bin/gen4-512-mixed.rs) at `0d72783` | Passed against `gen3-512-mixed` at [STC (+68.23 Elo)](https://plyforge.quickmind.co.uk/tests/45) and [LTC (+61.88 Elo)](https://plyforge.quickmind.co.uk/tests/46) |

**Pilot.** Datagen with mudskipper's PeSTO engine at a 10,000 soft-node limit played 225,000 games and stored 30,753,835 positions. Both pilots trained on the same 21,238,495 positions kept from those. They were first trained at eval scale 400, then retrained at 143, the K that `examples/fit-eval-scale.rs` fits to this data. Only the 143 networks are published. The WDL 0.40 run won the A/B and is published as `pilot-128`; it is the same file as the `pilot-128-wdl40` pre-release.

**Generation 1.** A second datagen run with the same PeSTO engine (mudskipper 0.12.6) at the same 10,000 soft-node limit stored 116,132,961 positions at 3,860 per second, of which 80,230,919 (69.1%) survive `filter.toml`. Interleaved with the pilot's 21,238,495 kept positions, that made 101,469,414, about 40 passes over the data in the 40 × 6,104 batches of 16,384. The eval scale stays at 143.

**Generation 2.** Plyforge generated 1,360,000 games of Gen1 self-play with 201,823,677 stored positions. The training set contains only the 142,616,861 positions that passed the filter. No older data was mixed in. The squared-error fit gave 127.9, rounded to 128. The RTX 5050 trained 40 superbatches of 8,705 batches of 16,384 in 9m 57s. The final running loss was 0.011017. The [published network](https://github.com/prozn/mudskipper-networks/releases/tag/gen2-256) is checkpoint 40.

Both SPRTs passed against Gen1 (`b8b58ba`) with one thread, 16 MB hash and [0, 10] nElo bounds. Both reached LLR 2.96 (−2.94, 2.94) with 100.0% reported LOS.

| Plyforge | Time control | Elo (95% CI) | nElo (95%) | Games | W / L / D | Penta (0–2) |
|---|---|---|---|---:|---|---|
| [STC #25](https://plyforge.quickmind.co.uk/tests/25) | 8+0.08 | +169.64 [127.90, 216.48] | 264.31 ± 67.2 | 226 | 127 / 24 / 75 | 1, 4, 28, 51, 29 |
| [LTC #26](https://plyforge.quickmind.co.uk/tests/26) | 40+0.4 | +201.07 [156.21, 252.96] | 353.26 ± 81.0 | 206 | 121 / 13 / 72 | 0, 3, 16, 57, 27 |

**Generation 3 mixed.** Plyforge produced 2,928,500 games of Gen2 self-play with 452,460,639 stored positions. The filter retained 316,454,930 positions (27.9% wins, 44.7% draws, 27.4% losses for the side to move). Interleaving those with the complete Gen2 training set added 142,616,861 positions. The mixed split was 28.5% wins, 43.4% draws and 28.1% losses. The squared-error fit gave 136.7, rounded to 137.

The RTX 5050 trained from scratch for 40 superbatches of 28,020 batches of 16,384 in 31m 40s. The final running loss was 0.010725. Checkpoint 40 was tested in [Mudskipper #153](https://github.com/prozn/mudskipper/pull/153) with one thread, 16 MB hash and [0, 10] nElo bounds.

Both SPRTs passed against Gen2. Each exceeded the upper LLR boundary of 2.94 (lower boundary −2.94) and reported 100.0% LOS.

| Plyforge | Time control | Elo (95% CI) | nElo (95%) | LLR | Games | W / L / D | Penta (0–2) |
|---|---|---|---|---:|---:|---|---|
| [STC #27](https://plyforge.quickmind.co.uk/tests/27) | 8+0.08 | +90.49 [62.50, 119.65] | 143.05 ± 42.5 | 3.02 | 322 | 131 / 48 / 143 | 2, 16, 61, 61, 21 |
| [LTC #28](https://plyforge.quickmind.co.uk/tests/28) | 40+0.4 | +81.08 [56.37, 106.61] | 145.89 ± 42.8 | 2.96 | 332 | 129 / 52 / 151 | 2, 11, 74, 66, 13 |

**Generation 3 fresh.** Checkpoint 40 uses just the 316,454,930 Gen2 self-play positions from the fresh shuffle described above. The squared-error fit gave 141.2, rounded to 141. The RTX 5050 trained from scratch for 40 superbatches of 19,315 batches of 16,384 in 21m 48s. The final running loss was 0.010392. Both recipes used approximately 40 passes. Fresh received 772,600 updates and mixed received 1,120,800, so the [head-to-head test](https://github.com/prozn/mudskipper/issues/151) compares the complete training recipes.

[STC #31](https://plyforge.quickmind.co.uk/tests/31) tested fresh against mixed at 8+0.08 with one thread, 16 MB hash and [0, 10] nElo bounds. Fresh failed the gain test with LLR −3.00 (−2.94, 2.94). The estimate was −2.96 Elo (95% CI −10.65 to +4.89), −6.51 ± 12.1 nElo and 22.8% LOS. Across 3,144 games fresh scored 786 wins, 822 losses and 1,536 draws. Penta (0–2) was 53, 400, 696, 376, 47.

Keep `gen3-256-mixed` as the control for the 512 experiment. Fresh did not establish a gain. The interval includes zero, so the result leaves the strength difference uncertain.

**Generation 3 mixed, width 512.** [Mudskipper #156](https://github.com/prozn/mudskipper/issues/156) doubled the hidden width and reused the mixed shuffle and fitted scale from the 256 control. Both runs used dual-perspective Chess768, SCReLU, AdamW, QA 255, QB 64, WDL weight 0.40 and cosine decay from 0.001 to 0.00000243. The RTX 5050 trained from scratch for 40 superbatches of 28,020 batches of 16,384 (1,120,800 updates) in 52m 10s, averaging 5.87 million positions/s. VRAM was sufficient. Peak usage was unrecorded.

Running training loss at checkpoints 10, 20, 30 and 40 was 0.010663, 0.010509, 0.010341 and 0.010248 respectively. Held-out validation was deferred.

Checkpoint 40 is 789,568 bytes, SHA-256 `589df7d8d3abfecb3cdc649a49e90a1eed3367ecdcacc17f1133f4aafa502dca`.

Tested in [Mudskipper #159](https://github.com/prozn/mudskipper/pull/159) with one thread, 16 MB hash and [0, 10] nElo bounds. Both SPRTs passed against `gen3-256-mixed` (`0c51412`). Each exceeded the upper LLR boundary of 2.94 (lower boundary −2.94) and reported 100.0% LOS.

| Plyforge | Time control | Elo (95% CI) | nElo (95%) | LLR | Games | W / L / D | Penta (0–2) |
|---|---|---|---|---:|---:|---|---|
| [STC #33](https://plyforge.quickmind.co.uk/tests/33) | 8+0.08 | +48.95 [29.59, 68.59] | 83.77 ± 32.1 | 2.99 | 490 | 158 / 88 / 244 | 3, 38, 104, 86, 14 |
| [LTC #34](https://plyforge.quickmind.co.uk/tests/34) | 40+0.4 | +43.86 [26.09, 61.84] | 79.52 ± 31.8 | 2.95 | 530 | 168 / 100 / 262 | 5, 34, 123, 94, 9 |

The wider network gains despite 13.5% lower native NPS. It is the default from Mudskipper 0.13.13.

## Generation 4 data

[Plyforge run 3](https://plyforge.quickmind.co.uk/datagen/3) used Mudskipper
[`debdebf`](https://github.com/prozn/mudskipper/commit/debdebff4affffc6133e1d1d27f06e685eb03991)
with Bench 3749559 for [#163](https://github.com/prozn/mudskipper/issues/163).
It recorded 6,775,250 games and 1,000,879,584 raw positions in 27,101 chunks
(4,247,427,336 bytes). Creation to completion took 43h 50m 07s, averaging
about 6,342 raw positions/s over that interval.

For each complete viriformat game, including its header and terminator,
compute keyed BLAKE2b with the ASCII key `mudskipper-163` and an 8-byte
digest. Interpret the digest as an unsigned big-endian integer and reserve
the game for validation when the remainder modulo 100 is zero. Identical
game records always stay together. Apply the Gen3 filter to both splits.
Exclude validation from both fits and training runs. Mix only the fresh
Gen3 shuffle into the fresh Gen4 training shuffle.

The split reserved 67,759 games (10,017,724 raw positions) for validation,
leaving 6,707,491 games (990,861,860 raw positions) for training. Both
splits passed validation. Filtering retained 7,168,230 validation positions
and 708,922,733 training positions (30.1% wins, 40.0% draws, 29.8% losses
for the side to move). The fresh squared-error optimum was 109.8.

**Generation 4 fresh.** The RTX 5050 trained checkpoint 40 from scratch
in 1h 21m 36s with the Gen3 512 recipe, 43,269 batches of 16,384 per
superbatch and 1,730,760 updates. Running loss fell from 0.012670 to
0.011028. The 789,568-byte export at scale 110 gave Bench 3122900 on
both `debdebf` and `659e1b0` with the candidate network and scale.

**Generation 4 mixed.** Interleaving the fresh Gen4 training shuffle with
316,454,930 fresh Gen3 positions gave 1,025,377,663 positions (29.4% wins,
41.5% draws, 29.1% losses for the side to move). The squared-error fit was
118.2, rounded to 118. Checkpoint 40 used the same recipe as Gen4 fresh
with 62,584 batches of 16,384 per superbatch and 2,503,360 updates.
Weighting the logged loss windows by their batch counts gives a final
superbatch mean of 0.010789. The 789,568-byte export at scale 118 gave
Bench 3760919 on `659e1b0` with the candidate network and scale.

**Generation 4 results.** [Mixed](https://github.com/prozn/mudskipper/pull/175)
(`45aaf94`) passed all three paired-opening SPRTs with one thread per side,
16 MB hash and [0, 10] nElo bounds. The controls were
[fresh](https://github.com/prozn/mudskipper/pull/174) (`9f45043`) and
Gen3 mixed on Mudskipper 0.14.0 (`659e1b0`). All scores are from the mixed side.

| Plyforge | Opponent | Time control | Elo (95% CI) | nElo (95%) | LLR | Games | W / L / D | Penta (0–2) |
|---|---|---|---|---|---:|---:|---|---|
| [STC #47](https://plyforge.quickmind.co.uk/tests/47) | Gen4 fresh | 8+0.08 | +6.48 [0.21, 12.53] | 12.92 ± 10.2 | 2.95 | 4,490 | 1,150 / 1,054 / 2,286 | 34, 534, 1039, 578, 60 |
| [STC #45](https://plyforge.quickmind.co.uk/tests/45) | Gen3 mixed | 8+0.08 | +68.23 [45.25, 91.79] | 117.58 ± 37.4 | 3.01 | 366 | 137 / 65 / 164 | 1, 22, 79, 66, 15 |
| [LTC #46](https://plyforge.quickmind.co.uk/tests/46) | Gen3 mixed | 40+0.4 | +61.88 [41.34, 82.85] | 120.49 ± 38.9 | 2.96 | 358 | 113 / 49 / 196 | 0, 21, 79, 73, 6 |

Selected `gen4-512-mixed` for Mudskipper 0.14.1. Mixed received 44.6% more
updates than fresh, so the comparison cannot isolate the effect of mixing.
[Held-out scoring](https://github.com/prozn/mudskipper-networks/issues/2) remains pending.
