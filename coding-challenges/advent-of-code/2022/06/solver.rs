use std::collections::HashSet;
pub fn solve(s: &str, part: u8) -> String {
    let n = if part == 1 { 4 } else { 14 };
    let bytes = s.trim().as_bytes();
    (n..=bytes.len())
        .find(|&i| bytes[i - n..i].iter().collect::<HashSet<_>>().len() == n)
        .expect("no marker")
        .to_string()
}
