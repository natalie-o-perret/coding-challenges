#[path = "../common.rs"]
mod common;
fn main() {
    assert_eq!(common::solve("shiny gold bags contain 2 dark red bags.\ndark red bags contain 3 muted blue bags.\nmuted blue bags contain no other bags.\nbright white bags contain 1 shiny gold bag.", 2), 8);
    println!(
        "Rust: {}",
        common::solve(&std::fs::read_to_string("../input.txt").unwrap(), 2)
    );
}
