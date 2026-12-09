#[path = "../core.rs"]
mod core;
fn main() {
    assert_eq!(core::solve(core::SAMPLE, 1), 50);
    assert_eq!(
        core::solve("[1518-01-01 00:00] Guard #1 begins shift", 1),
        0
    );
    println!(
        "Rust: {}",
        core::solve(&std::fs::read_to_string("../input.txt").unwrap(), 1)
    );
}
