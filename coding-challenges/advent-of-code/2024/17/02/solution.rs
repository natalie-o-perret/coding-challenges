#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(solver::loop_shift(&[0, 3, 5, 4, 3, 0]), 3);
    assert_eq!(solver::loop_shift(&[1, 0, 0, 3, 5, 4, 3, 0]), 0);
    assert_eq!(solver::quine(&[0, 3, 5, 4, 3, 0], 0, 0), 117440);
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), 2)
    );
}
