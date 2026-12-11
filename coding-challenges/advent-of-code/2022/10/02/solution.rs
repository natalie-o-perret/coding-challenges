#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(solver::solve(include_str!("../example.txt"), 2), "#####.");
    assert_eq!(
        solver::solve(&"noop\n".repeat(41), 2),
        format!("###{}\n#", ".".repeat(37))
    );
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), 2)
    );
}
