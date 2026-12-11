#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(solver::solve("ne,ne,sw,sw", 2), 2);
    assert_eq!(solver::solve("ne,ne,ne", 2), 3);
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), 2)
    );
}
