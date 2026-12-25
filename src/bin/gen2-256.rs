//! Generation 2 uses 142,616,861 filtered positions from Gen1 self-play alone.
//! Each superbatch covers approximately one pass over the shuffled file.

use training::Config;

fn main() {
    Config {
        name: "gen2-256",
        hidden: 256,
        dataset: "data/gen2.shuffled.bin",
        superbatches: 40,
        batches_per_superbatch: 8705,
        eval_scale: 128.0,
        wdl: 0.40,
    }
    .train();
}
