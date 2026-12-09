pub fn solve(s: &str, part: u8) -> String {
    let mut totals: Vec<i64> = s
        .trim()
        .split("\n\n")
        .map(|g| {
            g.split_whitespace()
                .map(|n| n.parse::<i64>().unwrap())
                .sum()
        })
        .collect();
    totals.sort_unstable();
    totals
        .iter()
        .rev()
        .take(if part == 1 { 1 } else { 3 })
        .sum::<i64>()
        .to_string()
}
