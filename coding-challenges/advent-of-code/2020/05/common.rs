use std::collections::BTreeSet;
pub fn solve(text: &str, part: usize) -> i64 {
    let mut seats = BTreeSet::new();
    for line in text.lines() {
        assert!(line.len() == 10);
        let mut id = 0;
        for (i, c) in line.bytes().enumerate() {
            assert!(if i < 7 {
                c == b'F' || c == b'B'
            } else {
                c == b'L' || c == b'R'
            });
            id = id * 2 + i64::from(c == b'B' || c == b'R');
        }
        assert!(seats.insert(id), "duplicate seat");
    }
    let max = *seats.last().expect("no seats");
    if part == 1 {
        return max;
    }
    let candidates: Vec<_> = (*seats.first().unwrap() + 1..max)
        .filter(|s| !seats.contains(s) && seats.contains(&(s - 1)) && seats.contains(&(s + 1)))
        .collect();
    assert!(candidates.len() == 1, "expected one missing seat");
    candidates[0]
}
