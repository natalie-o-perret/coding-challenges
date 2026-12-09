#[path = "../common.rs"]
mod common;
fn main() {
    assert_eq!(common::solve("1010\n1010\n1000\n500\n520", 1), 1020100);
    assert_eq!(common::solve("1010\n1010\n1000\n500\n520", 2), 260000000);
    println!(
        "Rust: {}",
        common::solve(&std::fs::read_to_string("../input.txt").unwrap(), 2)
    );
}
