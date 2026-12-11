fn solve(s: &str, part: u8) -> String {
    let mut rows: Vec<Vec<u64>> = s
        .trim()
        .lines()
        .map(|l| {
            let v: Vec<u64> = l.split_whitespace().map(|n| n.parse().unwrap()).collect();
            assert!(v.len() == 3 && v.iter().all(|n| *n > 0));
            v
        })
        .collect();
    if part == 2 {
        assert_eq!(rows.len() % 3, 0);
        rows = rows
            .chunks(3)
            .flat_map(|r| (0..3).map(move |j| vec![r[0][j], r[1][j], r[2][j]]))
            .collect();
    }
    rows.iter_mut()
        .filter(|r| {
            let mut a = r.to_vec();
            a.sort_unstable();
            a[0] > a[2] - a[1]
        })
        .count()
        .to_string()
}
fn main() {
    assert_eq!(
        solve(
            "101 301 501\n102 302 502\n103 303 503\n201 401 601\n202 402 602\n203 403 603",
            2
        ),
        ["3", "6"][2 as usize - 1]
    );
    let input = std::fs::read_to_string("../input.txt").unwrap();
    println!("Rust: {}", solve(&input, 2));
}
