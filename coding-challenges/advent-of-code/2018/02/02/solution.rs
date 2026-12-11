use std::collections::HashMap;

fn solve(source: &str) -> String {
    let mut seen = HashMap::new();
    let identifiers: Vec<_> = source.split_whitespace().collect();
    for identifier in &identifiers {
        assert!(
            identifier.bytes().all(|c| c.is_ascii_lowercase()),
            "invalid ID"
        );
    }
    for identifier in identifiers {
        for (i, c) in identifier.bytes().enumerate() {
            let common = format!("{}{}", &identifier[..i], &identifier[i + 1..]);
            let key = (i, common.clone());
            if seen.get(&key).is_some_and(|&old| old != c) {
                return common;
            }
            seen.insert(key, c);
        }
    }
    panic!("no pair differs at exactly one position");
}

fn main() {
    assert_eq!(solve("abcde fghij klmno pqrst fguij axcye wvxyz"), "fgij");
    assert_eq!(solve("abc abc axc"), "ac");
    assert_eq!(solve("ab ba abc fghij fguij"), "fgij");
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap())
    );
}
