fn solve(source: &str) -> String {
    aoc2023::solve(4, 1, source)
}

fn main() {
    aoc2023::check(4, 1);
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap())
    );
}
