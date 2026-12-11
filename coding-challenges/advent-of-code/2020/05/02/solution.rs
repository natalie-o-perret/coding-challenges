#[path = "../common.rs"]
mod common;
fn main() {
    assert_eq!(common::solve("FFFFFFBLRL\nFFFFFFBLRR\nFFFFFFBRLR", 2), 12);
    println!(
        "Rust: {}",
        common::solve(&std::fs::read_to_string("../input.txt").unwrap(), 2)
    );
}
