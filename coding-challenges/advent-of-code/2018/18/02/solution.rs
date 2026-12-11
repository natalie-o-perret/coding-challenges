#[path = "../solver.rs"]
mod solver;
fn solve(source: &str) -> usize {
    solver::solve(source, 1_000_000_000)
}
fn main() {
    solver::check();
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap())
    );
}
