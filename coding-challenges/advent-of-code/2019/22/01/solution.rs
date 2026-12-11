#[path = "../solver.rs"]
mod solver;
fn main() {
    solver::checks();
    println!(
        "Rust: {}",
        solver::answer(&std::fs::read_to_string("../input.txt").unwrap(), false)
    );
}
