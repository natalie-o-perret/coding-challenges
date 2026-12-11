#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(
        solver::solve(include_str!("../example.txt"), 2),
        "2713310158"
    );
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), 2)
    );
}
