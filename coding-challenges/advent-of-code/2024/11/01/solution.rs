use std::collections::HashMap;
fn stones(v: u128, n: u32, memo: &mut HashMap<(u128, u32), u128>) -> u128 {
    if n == 0 {
        return 1;
    }
    if let Some(&answer) = memo.get(&(v, n)) {
        return answer;
    }
    let text = v.to_string();
    let answer = if v == 0 {
        stones(1, n - 1, memo)
    } else if text.len() % 2 == 0 {
        let (a, b) = text.split_at(text.len() / 2);
        stones(a.parse().unwrap(), n - 1, memo)
            .checked_add(stones(b.parse().unwrap(), n - 1, memo))
            .unwrap()
    } else {
        stones(v.checked_mul(2024).expect("Stone overflow"), n - 1, memo)
    };
    memo.insert((v, n), answer);
    answer
}
pub fn solve(source: &str, n: u32) -> u128 {
    let mut memo = HashMap::new();
    let fields: Vec<_> = source.split_whitespace().collect();
    assert!(!fields.is_empty());
    fields
        .iter()
        .map(|s| {
            assert!(s.bytes().all(|c| c.is_ascii_digit()));
            stones(s.parse().unwrap(), n, &mut memo)
        })
        .try_fold(0u128, |a, b| a.checked_add(b))
        .expect("Count overflow")
}
fn main() {
    assert_eq!(solve("125 17", 25), 55312);
    assert_eq!(solve("125 17", 75), 65601038650482);
    assert_eq!(solve("1000", 1), 2);
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap(), 25)
    );
}
