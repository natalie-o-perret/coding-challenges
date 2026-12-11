#[path = "../01/solution.rs"]
#[allow(dead_code)]
mod first;
fn main() {
    assert_eq!(first::solve("2333133121414131402", true), 2858);
    assert_eq!(first::solve("12023", true), 12);
    println!(
        "Rust: {}",
        first::solve(&std::fs::read_to_string("../input.txt").unwrap(), true)
    );
}
