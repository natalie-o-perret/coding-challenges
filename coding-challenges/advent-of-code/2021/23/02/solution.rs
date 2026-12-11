#[path = "../../rust.rs"]
mod aoc;
fn solve(input: &str) -> String {
    aoc::solve(23, 2, input)
}
fn main() {
    aoc::check(23);
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap())
    );
}
