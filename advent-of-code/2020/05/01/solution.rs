#[path = "../common.rs"]
mod common;
fn main() {
    assert_eq!(common::solve("BFFFBBFRRR\nFFFBBBFRRR\nBBFFBBFRLL", 1), 820);
    println!(
        "Rust: {}",
        common::solve(&std::fs::read_to_string("../input.txt").unwrap(), 1)
    );
}
