#[path = "../solver.rs"]
mod solver;
fn main() {
    solver::checks();
    let (state, rules) = solver::parse(&std::fs::read_to_string("../input.txt").unwrap());
    println!("Rust: {}", solver::grow(&state, &rules, 20));
}
