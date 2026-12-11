#[path = "../solver.rs"]
mod solver;
fn main() {
    solver::check();
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), 30000000)
    );
}
