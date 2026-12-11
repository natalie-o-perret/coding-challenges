#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(solver::solve("{{<ab>},{<ab>},{<ab>},{<ab>}}", 2), 8);
    assert_eq!(solver::solve("<{o\"i!a,<{i<a>", 2), 10);
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), 2)
    );
}
