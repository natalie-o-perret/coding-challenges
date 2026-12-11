#[path = "../common.rs"]
mod common;
fn main() {
    assert_eq!(common::solve("ab\nac\n\nb", 2), 2);
    println!(
        "Rust: {}",
        common::solve(&std::fs::read_to_string("../input.txt").unwrap(), 2)
    );
}
