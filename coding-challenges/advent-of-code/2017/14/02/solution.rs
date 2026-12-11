#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(solver::region_count(&[0, 1, 129, 258]), 2);
    assert_eq!(solver::region_count(&[127, 128]), 2);
    assert_eq!(solver::solve("flqrgnkx", 2), 1242);
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), 2)
    );
}
