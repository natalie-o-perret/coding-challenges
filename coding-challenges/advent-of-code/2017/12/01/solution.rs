#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(solver::solve("0 <-> 2\n1 <-> 1\n2 <-> 0", 1), 2);
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), 1)
    );
}
