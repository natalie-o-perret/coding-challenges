use std::fs;
fn solve(source: &str) -> usize {
    let mut stack: Vec<u8> = Vec::new();
    for c in source.trim().bytes() {
        assert!(c.is_ascii_alphabetic(), "Expected ASCII letters");
        if stack.last().is_some_and(|p| p ^ c == 32) {
            stack.pop();
        } else {
            stack.push(c);
        }
    }
    stack.len()
}
fn main() {
    assert_eq!(solve("dabAcCaCBAcCcaDA"), 10);
    assert_eq!(solve("abBA"), 0);
    assert_eq!(solve("aabAAB"), 6);
    println!(
        "Rust: {}",
        solve(&fs::read_to_string("../input.txt").unwrap())
    );
}
