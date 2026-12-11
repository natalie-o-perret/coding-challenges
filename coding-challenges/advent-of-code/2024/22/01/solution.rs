#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(solver::step(123), 15887950);
    assert_eq!(solver::solve("1\n10\n100\n2024", 1), 37327623);
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), 1)
    );
}
