use std::fs;

fn is_nice(s: &str) -> bool {
    let vowels = s.bytes().filter(|c| b"aeiou".contains(c)).count();
    let has_double = s.as_bytes().windows(2).any(|pair| pair[0] == pair[1]);
    let has_forbidden = ["ab", "cd", "pq", "xy"].iter().any(|pair| s.contains(pair));
    vowels >= 3 && has_double && !has_forbidden
}

fn main() {
    assert!(is_nice("ugknbfddgicrmopn"));
    assert!(is_nice("aaa"));
    assert!(!is_nice("jchzalrnumimnmhp"));
    assert!(!is_nice("haegwjzuvuyypxyu"));
    assert!(!is_nice("dvszwmarrgswjxmb"));
    assert!(!is_nice(""));
    assert!(!is_nice("a"));
    assert!(!is_nice("aa"));
    assert!(!is_nice("aei"));
    assert!(is_nice("aeixx"));
    assert!(!is_nice("aaab"));
    assert!(!is_nice("aaacd"));
    assert!(!is_nice("aaapq"));
    assert!(!is_nice("aaaxy"));

    let content = fs::read_to_string("../input.txt").expect("Failed to read input file");
    let count = content.lines().filter(|s| is_nice(s)).count();
    println!("Rust: {}", count);
}
