#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(solver::solve("1\n2\n3\n2024", 2), 23);
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), 2)
    );
}
