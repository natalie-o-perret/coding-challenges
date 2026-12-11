#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(solver::trace(" |\n A\n"), ("A".to_string(), 2));
    println!(
        "Rust: {}",
        solver::trace(&std::fs::read_to_string("../input.txt").unwrap()).1
    );
}
