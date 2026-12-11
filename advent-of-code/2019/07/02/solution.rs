#[path = "../puzzle.rs"]
mod puzzle;
fn main() {
    assert!(puzzle::check());
    println!(
        "Rust: {}",
        puzzle::solve(&std::fs::read_to_string("../input.txt").unwrap(), 2)
    );
}
