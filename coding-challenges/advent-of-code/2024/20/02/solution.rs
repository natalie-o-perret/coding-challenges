#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(solver::solve("S#E.\n....\n....", 20, 2), 1);
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), 20, 100)
    );
}
