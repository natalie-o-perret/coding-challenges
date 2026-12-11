#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(solver::solve("1,0\n1,1\n1,2", 1, 3, 2), "4");
    assert_eq!(solver::solve("0,0", 1, 3, 1), "-1");
    println!(
        "Rust: {}",
        solver::solve(
            &std::fs::read_to_string("../input.txt").unwrap(),
            1,
            71,
            1024
        )
    );
}
