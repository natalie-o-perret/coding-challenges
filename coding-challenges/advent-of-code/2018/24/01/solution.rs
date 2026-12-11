#[path = "../battle.rs"]
mod battle;
fn solve(source: &str) -> i128 {
    let (winner, units) = battle::fight(&battle::parse(source), 0);
    assert!(winner >= 0, "Stalemate has no winning army");
    units
}
fn main() {
    battle::check();
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap())
    );
}
