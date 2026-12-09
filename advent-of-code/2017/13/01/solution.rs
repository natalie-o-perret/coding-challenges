#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(solver::solve("0: 3\n1: 2\n4: 4\n6: 4", 1), 24);
    assert_eq!(solver::solve("1: 1", 1), 1);
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), 1)
    );
}
