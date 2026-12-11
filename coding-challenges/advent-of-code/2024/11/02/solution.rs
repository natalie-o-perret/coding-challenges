#[path = "../01/solution.rs"]
#[allow(dead_code)]
mod first;
fn main() {
    assert_eq!(first::solve("125 17", 75), 65601038650482);
    println!(
        "Rust: {}",
        first::solve(&std::fs::read_to_string("../input.txt").unwrap(), 75)
    );
}
