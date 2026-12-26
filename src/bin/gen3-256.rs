mod common;

fn main() -> Result<(), String> {
    common::run("gen3-256", 256, "data/gen3.shuffled.bin")
}
