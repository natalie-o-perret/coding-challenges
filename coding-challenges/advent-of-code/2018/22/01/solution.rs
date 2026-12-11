#[path = "../solver.rs"]
mod solver;
fn solve(source: &str) -> i64 {
    solver::solve_mode(source, true).0
}
fn main() {
    solver::check();
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap())
    );
}
