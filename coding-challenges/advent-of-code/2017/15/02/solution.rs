#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(solver::judge(65, 8921, 5, 1, 1), 1);
    assert_eq!(solver::judge(65, 8921, 1056, 4, 8), 1);
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), 2)
    );
}
