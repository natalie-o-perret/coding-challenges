fn solve(source: &str) -> String {
    aoc2023::solve(17, 1, source)
}

fn main() {
    aoc2023::check(17, 1);
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap())
    );
}
