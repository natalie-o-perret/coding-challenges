fn solve(source: &str) -> String {
    aoc2023::solve(16, 1, source)
}

fn main() {
    aoc2023::check(16, 1);
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap())
    );
}
