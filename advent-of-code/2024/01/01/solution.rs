fn number(s: &str) -> i128 {
    s.trim().parse::<i64>().expect("invalid integer") as i128
}
fn solve(source: &str, part2: bool) -> i128 {
    let rows: Vec<Vec<i128>> = source
        .lines()
        .filter(|l| !l.trim().is_empty())
        .map(|l| l.split_whitespace().map(number).collect())
        .collect();
    assert!(rows.iter().all(|r| r.len() == 2), "expected two columns");
    let mut a: Vec<_> = rows.iter().map(|r| r[0]).collect();
    let mut b: Vec<_> = rows.iter().map(|r| r[1]).collect();
    a.sort();
    b.sort();
    let mut counts = std::collections::HashMap::new();
    for &n in &b {
        *counts.entry(n).or_insert(0i128) += 1;
    }
    a.iter()
        .zip(&b)
        .map(|(&x, &y)| {
            if part2 {
                x.checked_mul(*counts.get(&x).unwrap_or(&0)).unwrap()
            } else {
                (x - y).abs()
            }
        })
        .try_fold(0i128, |a, b| a.checked_add(b))
        .expect("answer overflow")
}

fn main() {
    assert_eq!(solve("1 3\n2 2\n3 3\n", false), 2);
    assert_eq!(solve("1 3\n2 2\n3 3\n", true), 8);
    let s = std::fs::read_to_string("../input.txt").expect("read input");
    println!("Rust: {}", solve(&s, false));
}
