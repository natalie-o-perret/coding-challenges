#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(solver::dance("s1,x3/4,pe/b", 5, 1), "baedc");
    assert_eq!(solver::dance("s1,x3/4,pe/b", 5, 2), "ceadb");
    assert_eq!(solver::dance("s1,x3/4,pe/b", 5, 1_000_000_000), "abcde");
    println!(
        "Rust: {}",
        solver::solve(&std::fs::read_to_string("../input.txt").unwrap(), 1)
    );
}
