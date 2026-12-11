#[path = "../common.rs"]
mod common;
fn main() {
    assert_eq!(common::solve("ab\nac\n\nb", 1), 4);
    println!(
        "Rust: {}",
        common::solve(&std::fs::read_to_string("../input.txt").unwrap(), 1)
    );
}
