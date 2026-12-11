use std::fs;
fn solve(source: &str) -> usize {
    let polymer = source.trim().as_bytes();
    assert!(
        polymer.iter().all(u8::is_ascii_alphabetic),
        "Expected ASCII letters"
    );
    (b'a'..=b'z')
        .map(|skip| {
            let mut stack: Vec<u8> = Vec::new();
            for &c in polymer {
                if c.to_ascii_lowercase() == skip {
                    continue;
                }
                if stack.last().is_some_and(|p| p ^ c == 32) {
                    stack.pop();
                } else {
                    stack.push(c);
                }
            }
            stack.len()
        })
        .min()
        .unwrap()
}
fn main() {
    assert_eq!(solve("dabAcCaCBAcCcaDA"), 4);
    assert_eq!(solve("abBA"), 0);
    assert_eq!(solve("aabAAB"), 0);
    println!(
        "Rust: {}",
        solve(&fs::read_to_string("../input.txt").unwrap())
    );
}
