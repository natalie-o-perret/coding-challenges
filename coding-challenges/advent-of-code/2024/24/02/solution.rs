#[path = "../solver.rs"]
mod wires;

fn solve(source: &str) -> String {
    let (values, gates) = wires::parse(source);
    wires::repair(&values, &gates, 4)
}

fn main() {
    wires::self_test();
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap())
    );
}
