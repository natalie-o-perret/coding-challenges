#[path = "../common.rs"]
mod common;
fn main() {
    assert_eq!(common::solve("jmp +0\nacc +4", 2), 4);
    assert_eq!(common::solve("nop +0\nacc +3\njmp -1\nacc +7", 2), 10);
    assert_eq!(
        common::solve("nop +0\nnop +9223372036854775807\njmp -1", 2),
        0
    );
    println!(
        "Rust: {}",
        common::solve(&std::fs::read_to_string("../input.txt").unwrap(), 2)
    );
}
