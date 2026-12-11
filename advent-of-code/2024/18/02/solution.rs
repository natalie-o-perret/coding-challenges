#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(solver::solve("1,0\n1,1\n1,2", 2, 3, 0), "1,2");
    assert_eq!(solver::solve("0,0", 2, 3, 0), "0,0");
    println!(
        "Rust: {}",
        solver::solve(
            &std::fs::read_to_string("../input.txt").unwrap(),
            2,
            71,
            1024
        )
    );
}
