#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(
        solver::solve(include_str!("../example.txt"), 2),
        "1623178306"
    );
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), 2)
    );
}
