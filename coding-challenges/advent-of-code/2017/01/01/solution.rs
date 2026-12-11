fn solve(source: &str, part: u8) -> String {
    let s = source.trim().as_bytes();
    assert!(!s.is_empty() && s.iter().all(u8::is_ascii_digit));
    assert!(part == 1 || s.len() % 2 == 0);
    let step = if part == 1 { 1 } else { s.len() / 2 };
    s.iter()
        .enumerate()
        .filter(|(i, c)| **c == s[(i + step) % s.len()])
        .map(|(_, c)| i64::from(c - b'0'))
        .sum::<i64>()
        .to_string()
}
fn main() {
    assert_eq!(solve("1212", 1), "0");
    assert_eq!(solve("1111", 1), "4");
    assert_eq!(solve("1122", 1), "3");
    let input = std::fs::read_to_string("../input.txt").unwrap();
    println!("Rust: {}", solve(&input, 1));
}
