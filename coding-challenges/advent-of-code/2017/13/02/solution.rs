#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(solver::solve("0: 3\n1: 2\n4: 4\n6: 4", 2), 10);
    assert_eq!(solver::solve("1: 1", 2), -1);
    assert_eq!(solver::solve("0: 2\n1: 2", 2), -1);
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), 2)
    );
}
