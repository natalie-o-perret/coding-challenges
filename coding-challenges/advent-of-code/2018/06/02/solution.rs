#[path = "../core.rs"]
mod core;
fn main() {
    assert_eq!(core::solve("1, 1\n1, 6\n8, 3\n3, 4\n5, 5\n8, 9", 2, 32), 16);
    assert_eq!(core::solve("0,0", 2, 3), 13);
    assert_eq!(core::solve("0,0\n100,100", 2, 10), 0);
    println!(
        "Rust: {}",
        core::solve(&std::fs::read_to_string("../input.txt").unwrap(), 2, 10000)
    );
}
