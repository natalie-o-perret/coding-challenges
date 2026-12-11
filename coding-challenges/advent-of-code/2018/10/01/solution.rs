#[path = "../solver.rs"]
mod solver;
fn main() {
    solver::checks();
    let points = solver::parse(&std::fs::read_to_string("../input.txt").unwrap());
    println!(
        "Rust: {}",
        solver::render(&points, solver::alignment(&points))
    );
}
