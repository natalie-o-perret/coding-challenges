use std::fs;

fn recipes_after(count: usize) -> String {
    let mut scores = vec![3u8, 7];
    let (mut a, mut b) = (0, 1);
    while scores.len() < count.checked_add(10).unwrap() {
        let total = scores[a] + scores[b];
        if total >= 10 {
            scores.push(1);
        }
        scores.push(total % 10);
        a = (a + scores[a] as usize + 1) % scores.len();
        b = (b + scores[b] as usize + 1) % scores.len();
    }
    scores[count..count + 10]
        .iter()
        .map(|d| char::from(b'0' + d))
        .collect()
}
fn solve(source: &str) -> String {
    let text = source.trim();
    assert!(!text.is_empty() && text.bytes().all(|c| c.is_ascii_digit()));
    recipes_after(text.parse().unwrap())
}
fn main() {
    assert_eq!(recipes_after(0), "3710101245");
    assert_eq!(recipes_after(9), "5158916779");
    assert_eq!(recipes_after(5), "0124515891");
    assert_eq!(recipes_after(2018), "5941429882");
    println!(
        "Rust: {}",
        solve(&fs::read_to_string("../input.txt").unwrap())
    );
}
