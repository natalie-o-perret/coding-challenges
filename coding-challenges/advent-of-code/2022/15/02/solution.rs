#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(
        solver::solve(include_str!("../example.txt"), 2),
        "16000004000000"
    );
    assert_eq!(
        solver::distress("Sensor at x=0, y=0: closest beacon is at x=3, y=0", 2),
        8000002
    );
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), 2)
    );
}
