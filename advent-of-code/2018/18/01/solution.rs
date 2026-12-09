#[path = "../solver.rs"]
mod solver;
fn solve(source: &str) -> usize {
    solver::solve(source, 10)
}
fn main() {
    solver::check();
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap())
    );
}
