#[path = "../core.rs"]
mod core;
fn main() {
    assert_eq!(
        core::solve("1, 1\n1, 6\n8, 3\n3, 4\n5, 5\n8, 9", 1, 10000),
        17
    );
    assert_eq!(core::solve("0,0", 1, 10000), 0);
    println!(
        "Rust: {}",
        core::solve(&std::fs::read_to_string("../input.txt").unwrap(), 1, 10000)
    );
}
