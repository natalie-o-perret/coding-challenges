fn number(s: &str) -> i128 {
    s.trim().parse::<i64>().expect("invalid integer") as i128
}
fn safe(row: &[i128]) -> bool {
    [-1, 1].iter().any(|sign| {
        row.windows(2)
            .all(|p| (1..=3).contains(&((p[1] - p[0]) * sign)))
    })
}
fn solve(source: &str, part2: bool) -> i128 {
    source
        .lines()
        .filter(|l| !l.trim().is_empty())
        .map(|l| l.split_whitespace().map(number).collect::<Vec<_>>())
        .filter(|r| {
            safe(r)
                || part2
                    && (0..r.len()).any(|i| {
                        safe(
                            &r.iter()
                                .enumerate()
                                .filter(|(j, _)| *j != i)
                                .map(|(_, n)| *n)
                                .collect::<Vec<_>>(),
                        )
                    })
        })
        .count() as i128
}

fn main() {
    assert_eq!(solve("1 2 3\n3 2 1\n1 5 6\n1 2 7 3\n1 1\n", false), 2);
    assert_eq!(solve("1 2 3\n3 2 1\n1 5 6\n1 2 7 3\n1 1\n", true), 5);
    let s = std::fs::read_to_string("../input.txt").expect("read input");
    println!("Rust: {}", solve(&s, false));
}
