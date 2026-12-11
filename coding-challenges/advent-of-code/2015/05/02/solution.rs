use std::fs;

fn is_nice(s: &str) -> bool {
    let bytes = s.as_bytes();
    let has_pair = bytes
        .windows(2)
        .enumerate()
        .any(|(i, pair)| bytes[i + 2..].windows(2).any(|candidate| candidate == pair));
    has_pair && bytes.windows(3).any(|window| window[0] == window[2])
}

fn main() {
    // Test cases with assertions
    assert_eq!(is_nice("qjhvhtzxzqqjkmpb"), true);
    assert_eq!(is_nice("xxyxx"), true);
    assert_eq!(is_nice("uurcxstgmygtbstg"), false);
    assert_eq!(is_nice("ieodomkazucvgmuy"), false);
    assert!(!is_nice(""));
    assert!(!is_nice("a"));
    assert!(!is_nice("aa"));
    assert!(!is_nice("aaa"));
    assert!(is_nice("aaaa"));

    // Read input and calculate result
    let content = fs::read_to_string("../input.txt").expect("Failed to read input file");

    let count = content.lines().filter(|&s| is_nice(s)).count();
    println!("Rust: {}", count);
}
