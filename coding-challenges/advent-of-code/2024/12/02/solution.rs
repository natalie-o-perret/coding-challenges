#[path = "../01/solution.rs"]
#[allow(dead_code)]
mod first;
fn main() {
    assert_eq!(first::solve("AAA\nABA\nAAA", true), 68);
    println!(
        "Rust: {}",
        first::solve(&std::fs::read_to_string("../input.txt").unwrap(), true)
    );
}
