pub fn solve(text: &str, part: u8) -> i64 {
    text.split_whitespace()
        .map(|s| {
            let mass: i64 = s.parse().unwrap();
            assert!(mass >= 0);
            let mut fuel = mass / 3 - 2;
            let mut total = if part == 1 { fuel } else { fuel.max(0) };
            while part == 2 && fuel > 0 {
                fuel = (fuel / 3 - 2).max(0);
                total += fuel;
            }
            total
        })
        .sum()
}
pub fn check() -> bool {
    solve("12 14 1969 100756", 1) == 34241
        && solve("12 14 1969 100756", 2) == 51316
        && solve("0 2", 2) == 0
        && solve("2", 1) == -2
}
