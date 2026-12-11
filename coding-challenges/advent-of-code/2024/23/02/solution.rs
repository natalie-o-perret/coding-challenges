#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(solver::solve("a-b\nb-c\nc-a\nc-d", 2), "a,b,c");
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), 2)
    );
}
