mod common;

fn main() -> Result<(), String> {
    common::run("gen3-512-mixed", 512, "data/gen3-mixed.shuffled.bin")
}
