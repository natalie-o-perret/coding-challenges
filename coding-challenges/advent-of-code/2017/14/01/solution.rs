#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(solver::solve("flqrgnkx", 1), 8108);
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), 1)
    );
}
