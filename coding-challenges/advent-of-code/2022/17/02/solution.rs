#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(solver::tower("<", 1000000000000), 2200000000000);
    assert_eq!(solver::tower(">", 1000000000000), 2600000000000);
    assert_eq!(
        solver::solve(include_str!("../example.txt"), 2),
        "1514285714288"
    );
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), 2)
    );
}
