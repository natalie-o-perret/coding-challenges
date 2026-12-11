fn solve(source: &str, part: u8) -> String {
    source
        .lines()
        .map(|line| {
            let row: Vec<i64> = line
                .split_whitespace()
                .map(|s| s.parse().unwrap())
                .collect();
            assert!(!row.is_empty() && row.iter().all(|n| *n > 0));
            if part == 1 {
                *row.iter().max().unwrap() - *row.iter().min().unwrap()
            } else {
                let mut pairs = Vec::new();
                for (i, &a) in row.iter().enumerate() {
                    for &b in &row[i + 1..] {
                        if a.max(b) % a.min(b) == 0 {
                            pairs.push(a.max(b) / a.min(b));
                        }
                    }
                }
                assert_eq!(pairs.len(), 1);
                pairs[0]
            }
        })
        .sum::<i64>()
        .to_string()
}
fn main() {
    assert_eq!(solve("2 4\n3 9", 1), "8");
    assert_eq!(solve("5 9 2 8\n9 4 7 3\n3 8 6 5", 1), "18");
    let input = std::fs::read_to_string("../input.txt").unwrap();
    println!("Rust: {}", solve(&input, 1));
}
