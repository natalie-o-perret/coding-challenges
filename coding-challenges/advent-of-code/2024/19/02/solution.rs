#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(solver::solve("a, aa\n\naaa\nb", 2), 3);
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), 2)
    );
}
