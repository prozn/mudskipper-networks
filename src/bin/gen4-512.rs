mod common;

fn main() -> Result<(), String> {
    common::run("gen4-512", 512, "data/gen4.shuffled.bin")
}
