#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(solver::solve(include_str!("../example.txt"), 1), "11999999");
    assert_eq!(
        solver::coverage("Sensor at x=0, y=0: closest beacon is at x=2, y=0", 0),
        4
    );
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), 1)
    );
}
