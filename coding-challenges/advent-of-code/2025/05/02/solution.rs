use std::fs;

fn number(s: &str) -> u64 {
    assert!(
        !s.is_empty() && s.bytes().all(|c| c.is_ascii_digit()),
        "invalid ID"
    );
    s.parse().expect("ID exceeds u64")
}

fn solve(source: &str) -> u128 {
    let text = source.replace("\r\n", "\n");
    let sections: Vec<_> = text.trim().split("\n\n").collect();
    assert_eq!(sections.len(), 2, "expected ranges and IDs");
    for id in sections[1].lines() {
        number(id);
    }
    let mut ranges: Vec<_> = sections[0]
        .lines()
        .map(|line| {
            let parts: Vec<_> = line.split('-').collect();
            assert_eq!(parts.len(), 2, "invalid range");
            let (low, high) = (number(parts[0]) as u128, number(parts[1]) as u128);
            assert!(low <= high, "reversed range");
            (low, high)
        })
        .collect();
    ranges.sort_unstable();
    let (mut total, mut next) = (0u128, 0u128);
    for (low, high) in ranges {
        let start = low.max(next);
        if start <= high {
            total = total.checked_add(high - start + 1).expect("total overflow");
        }
        next = next.max(high + 1);
    }
    total
}

fn main() {
    assert_eq!(solve("2-4\n4-6\n9-9\n\n1\n2\n6\n9\n"), 6);
    assert_eq!(solve("0-0\n1-1\n0-1\n\n9\n"), 2);
    assert_eq!(solve("18446744073709551615-18446744073709551615\n\n0\n"), 1);
    println!(
        "Rust: {}",
        solve(&fs::read_to_string("../input.txt").unwrap())
    );
}
