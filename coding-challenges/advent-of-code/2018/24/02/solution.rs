#[path = "../battle.rs"]
mod battle;
fn solve(source: &str) -> i128 {
    battle::minimum_winning_boost(&battle::parse(source))
}
fn main() {
    battle::check();
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap())
    );
}
