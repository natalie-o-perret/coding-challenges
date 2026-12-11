use std::fs;

fn recipes_before(text: &str) -> usize {
    assert!(!text.is_empty() && text.bytes().all(|c| c.is_ascii_digit()));
    let target: Vec<_> = text.bytes().map(|c| c - b'0').collect();
    let mut scores = vec![3u8, 7];
    if let Some(i) = scores.windows(target.len()).position(|s| s == target) {
        return i;
    }
    let (mut a, mut b) = (0, 1);
    loop {
        let total = scores[a] + scores[b];
        if total >= 10 {
            scores.push(1);
            if scores.ends_with(&target) {
                return scores.len() - target.len();
            }
        }
        scores.push(total % 10);
        if scores.ends_with(&target) {
            return scores.len() - target.len();
        }
        a = (a + scores[a] as usize + 1) % scores.len();
        b = (b + scores[b] as usize + 1) % scores.len();
    }
}
fn solve(source: &str) -> usize {
    recipes_before(source.trim())
}
fn main() {
    for (text, expected) in [
        ("3", 0),
        ("7", 1),
        ("37", 0),
        ("1", 2),
        ("10", 2),
        ("51589", 9),
        ("01245", 5),
        ("59414", 2018),
    ] {
        assert_eq!(solve(text), expected);
    }
    println!(
        "Rust: {}",
        solve(&fs::read_to_string("../input.txt").unwrap())
    );
}
