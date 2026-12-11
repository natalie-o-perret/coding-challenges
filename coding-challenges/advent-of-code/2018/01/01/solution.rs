fn solve(source: &str) -> i128 {
    let values: Vec<i128> = source
        .split_whitespace()
        .map(|s| s.parse().expect("invalid frequency"))
        .collect();
    assert!(!values.is_empty(), "empty frequency list");
    values
        .into_iter()
        .try_fold(0i128, |a, b| a.checked_add(b))
        .expect("frequency overflow")
}

fn main() {
    assert_eq!(solve("+1\n-2\n+3\n+1"), 3);
    assert_eq!(solve("-4\n+4"), 0);
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap())
    );
}
