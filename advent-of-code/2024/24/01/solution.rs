#[path = "../solver.rs"]
mod wires;

fn solve(source: &str) -> u128 {
    let (values, gates) = wires::parse(source);
    wires::evaluate(&values, &gates)
}

fn main() {
    wires::self_test();
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap())
    );
}
