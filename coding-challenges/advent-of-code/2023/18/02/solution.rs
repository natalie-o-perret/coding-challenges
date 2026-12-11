fn solve(source: &str) -> String {
    aoc2023::solve(18, 2, source)
}

fn main() {
    aoc2023::check(18, 2);
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap())
    );
}
