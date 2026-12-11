#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(solver::solve("{{<ab>},{<ab>},{<ab>},{<ab>}}", 1), 9);
    assert_eq!(solver::solve("{{<!!>},{<!!>}}", 2), 0);
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), 1)
    );
}
