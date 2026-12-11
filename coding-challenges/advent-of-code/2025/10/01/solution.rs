#[path = "../solver.rs"]
mod solver;
fn main() {
    solver::self_test();
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), false)
    );
}
