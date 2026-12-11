#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(solver::bridges("0/1\n0/1\n1/1"), (4, 4));
    assert_eq!(solver::bridges("0/9\n0/1\n1/1"), (9, 3));
    println!(
        "Rust: {}",
        solver::bridges(&std::fs::read_to_string("../input.txt").unwrap()).1
    );
}
