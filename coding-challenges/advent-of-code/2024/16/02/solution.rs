#[path = "../01/solution.rs"]
#[allow(dead_code)]
mod first;
fn main() {
    assert_eq!(
        first::solve("#######\n#.....#\n#S#.#E#\n#.....#\n#######", true),
        12
    );
    println!(
        "Rust: {}",
        first::solve(&std::fs::read_to_string("../input.txt").unwrap(), true)
    );
}
