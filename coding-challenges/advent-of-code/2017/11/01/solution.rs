#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(solver::solve("ne,ne,sw,sw", 1), 0);
    assert_eq!(solver::solve("se,sw,se,sw,sw", 1), 3);
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), 1)
    );
}
