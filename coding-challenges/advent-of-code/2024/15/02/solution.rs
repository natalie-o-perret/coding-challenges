#[path = "../01/solution.rs"]
#[allow(dead_code)]
mod first;
fn main() {
    assert_eq!(
        first::solve("#####\n#.#.#\n#.O.#\n#.@.#\n#####\n\n^", true),
        204
    );
    println!(
        "Rust: {}",
        first::solve(&std::fs::read_to_string("../input.txt").unwrap(), true)
    );
}
