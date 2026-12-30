mod common;

fn main() -> Result<(), String> {
    common::run("gen4-512-mixed", 512, "data/gen4-mixed.shuffled.bin")
}
