#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(solver::solve(include_str!("../example.txt"), 1), "2=-1=0");
    assert_eq!(solver::solve("=\n", 1), "=");
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), 1)
    );
}
