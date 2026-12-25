//! Pilot network, WDL blend 0.40: 15–20M positions, about one pass per superbatch.

use training::Config;

fn main() {
    Config {
        name: "pilot-128-wdl40",
        hidden: 128,
        dataset: "data/pilot.shuffled.bin",
        superbatches: 20,
        batches_per_superbatch: 1024,
        eval_scale: 143.0,
        wdl: 0.40,
    }
    .train();
}
