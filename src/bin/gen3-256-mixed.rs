mod common;

fn main() -> Result<(), String> {
    common::run("gen3-256-mixed", "data/gen3-mixed.shuffled.bin")
}
