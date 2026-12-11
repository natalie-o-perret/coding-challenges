#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(solver::solve(include_str!("../example.txt"), 1), "276");
    assert_eq!(
        solver::geodes([[1, 0, 0], [1, 0, 0], [1, 1, 0], [1, 0, 1]], 7),
        1
    );
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), 1)
    );
}
