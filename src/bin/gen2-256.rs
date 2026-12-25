//! Generation 2 uses 142,616,861 filtered positions from Gen1 self-play alone.
//! Each superbatch covers approximately one pass over the shuffled file.

use training::Config;

const GEN2: Config = Config {
    name: "gen2-256",
    hidden: 256,
    dataset: "data/gen2.shuffled.bin",
    superbatches: 40,
    batches_per_superbatch: 8705,
    eval_scale: 128.0,
    wdl: 0.40,
};

fn main() -> std::process::ExitCode {
    let mut args = std::env::args_os().skip(1);
    let config = match (args.next(), args.next()) {
        (None, None) => GEN2,
        (Some(flag), None) if flag == "--benchmark" => Config {
            name: "gen2-256-benchmark",
            superbatches: 2,
            batches_per_superbatch: 512,
            ..GEN2
        },
        _ => {
            eprintln!("Usage: gen2-256 [--benchmark]");
            return std::process::ExitCode::FAILURE;
        }
    };
    config.train();
    std::process::ExitCode::SUCCESS
}
