#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(solver::solve("029A", 25), 2379451789590);
    assert_eq!(
        solver::solve("029A\n980A\n179A\n456A\n379A", 25),
        154115708116294
    );
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), 25)
    );
}
