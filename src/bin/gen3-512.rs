mod common;

fn main() -> Result<(), String> {
    common::run("gen3-512", 512, "data/gen3.shuffled.bin")
}
