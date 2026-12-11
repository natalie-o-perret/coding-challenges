#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(solver::infect("..#\n#..\n...", 7, false), 5);
    assert_eq!(solver::infect("..#\n#..\n...", 100, true), 26);
    println!(
        "Rust: {}",
        solver::infect(
            &std::fs::read_to_string("../input.txt").unwrap(),
            10000000,
            true
        )
    );
}
