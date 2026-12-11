#[path = "../common.rs"]
mod common;
fn main() {
    assert_eq!(
        common::solve("1-3 a: abcde\n1-3 b: cdefg\n2-9 c: ccccccccc", 2),
        1
    );
    println!(
        "Rust: {}",
        common::solve(&std::fs::read_to_string("../input.txt").unwrap(), 2)
    );
}
