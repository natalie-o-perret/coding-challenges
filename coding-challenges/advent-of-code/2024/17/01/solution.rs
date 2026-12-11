#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(
        solver::run(&[0, 1, 5, 4, 3, 0], 729, 0, 0, 20),
        Some(vec![4, 6, 3, 5, 6, 3, 5, 2, 1, 0])
    );
    assert_eq!(
        solver::run(&[6, 1, 7, 2, 4, 0, 1, 3, 2, 5, 5, 5], 20, 0, 0, 20),
        Some(vec![4])
    );
    assert_eq!(solver::run(&[3, 0], 1, 0, 0, 20), None);
    assert_eq!(
        solver::run(&[3, 3, 0, 5, 4, 3, 6, 0], 1, 0, 0, 20),
        Some(vec![1])
    );
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), 1)
    );
}
