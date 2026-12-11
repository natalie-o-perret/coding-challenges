#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(solver::solve(&"noop\n".repeat(300), 1), "720");
    assert_eq!(solver::solve(include_str!("../example.txt"), 1), "0");
    assert_eq!(solver::solve(&"noop\n".repeat(20), 1), "20");
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), 1)
    );
}
