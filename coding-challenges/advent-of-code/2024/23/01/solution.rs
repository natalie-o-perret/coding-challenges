#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(solver::solve("ta-a\na-b\nb-ta", 1), "1");
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), 1)
    );
}
