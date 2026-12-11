#[path = "../common.rs"]
mod common;
fn main() {
    assert_eq!(common::solve("jmp +0\nacc +4", 1), 0);
    println!(
        "Rust: {}",
        common::solve(&std::fs::read_to_string("../input.txt").unwrap(), 1)
    );
}
