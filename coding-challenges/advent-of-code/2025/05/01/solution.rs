use std::fs;

fn number(s: &str) -> u64 {
    assert!(
        !s.is_empty() && s.bytes().all(|c| c.is_ascii_digit()),
        "invalid ID"
    );
    s.parse().expect("ID exceeds u64")
}

fn solve(source: &str) -> usize {
    let text = source.replace("\r\n", "\n");
    let sections: Vec<_> = text.trim().split("\n\n").collect();
    assert_eq!(sections.len(), 2, "expected ranges and IDs");
    let ranges: Vec<_> = sections[0]
        .lines()
        .map(|line| {
            let parts: Vec<_> = line.split('-').collect();
            assert_eq!(parts.len(), 2, "invalid range");
            let (low, high) = (number(parts[0]), number(parts[1]));
            assert!(low <= high, "reversed range");
            (low, high)
        })
        .collect();
    sections[1]
        .lines()
        .map(number)
        .filter(|id| ranges.iter().any(|&(low, high)| low <= *id && *id <= high))
        .count()
}

fn main() {
    assert_eq!(solve("2-4\n4-6\n9-9\n\n1\n2\n6\n9\n"), 3);
    assert_eq!(solve("0-0\n\n0\n0\n1\n"), 2);
    println!(
        "Rust: {}",
        solve(&fs::read_to_string("../input.txt").unwrap())
    );
}
