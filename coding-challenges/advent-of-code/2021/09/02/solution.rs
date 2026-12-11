#[path = "../../rust.rs"]
mod aoc;
fn solve(input: &str) -> String {
    aoc::solve(9, 2, input)
}
fn main() {
    aoc::check(9);
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap())
    );
}
