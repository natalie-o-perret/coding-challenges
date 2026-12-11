#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(solver::tower("<", 1000), 2200);
    assert_eq!(solver::tower(">", 1000), 2600);
    assert_eq!(solver::solve(include_str!("../example.txt"), 1), "3068");
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), 1)
    );
}
