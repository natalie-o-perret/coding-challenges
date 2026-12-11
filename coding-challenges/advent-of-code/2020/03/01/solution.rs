#[path = "../common.rs"]
mod common;
fn main() {
    assert_eq!(common::solve("#..\n###\n###\n###\n###", 1), 4);
    println!(
        "Rust: {}",
        common::solve(&std::fs::read_to_string("../input.txt").unwrap(), 1)
    );
}
