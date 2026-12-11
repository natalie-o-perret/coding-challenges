fn solve(source: &str, maximum: u64) -> (Option<u64>, u64) {
    let mut ranges: Vec<(u64, u64)> = source
        .lines()
        .filter(|l| !l.trim().is_empty())
        .map(|l| {
            let (a, b) = l.trim().split_once('-').expect("Invalid range");
            let (a, b) = (a.parse().unwrap(), b.parse().unwrap());
            assert!(a <= b && b <= maximum);
            (a, b)
        })
        .collect();
    ranges.push((maximum + 1, maximum + 1));
    ranges.sort_unstable();
    let (mut cursor, mut count, mut first) = (0, 0, None);
    for (a, b) in ranges {
        if a > cursor {
            first = first.or(Some(cursor));
            count += a - cursor;
        }
        cursor = cursor.max(b + 1);
    }
    (first, count)
}
fn main() {
    assert_eq!(solve("5-8\n0-2\n4-7", 9), (Some(3), 2));
    assert_eq!(solve("0-4294967295", 4294967295), (None, 0));
    println!(
        "Rust: {}",
        solve(
            &std::fs::read_to_string("../input.txt").unwrap(),
            4294967295
        )
        .0
        .expect("No allowed address")
    );
}
