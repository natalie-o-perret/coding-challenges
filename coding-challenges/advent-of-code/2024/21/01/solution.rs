#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(solver::solve("029A", 2), 1972);
    assert_eq!(solver::solve("029A\n980A\n179A\n456A\n379A", 2), 126384);
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), 2)
    );
}
