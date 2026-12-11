use std::{env, fs};
fn solve(text: &str, size: usize) -> String {
    let seed = text.trim().as_bytes();
    assert!(!seed.is_empty() && seed.iter().all(|&b| b == b'0' || b == b'1') && size > 0);
    let mut lengths = vec![seed.len()];
    while *lengths.last().unwrap() < size {
        lengths.push(lengths.last().unwrap().checked_mul(2).unwrap() + 1);
    }
    fn parity(seed: &[u8], lengths: &[usize], level: usize, count: usize) -> u8 {
        if level == 0 {
            return seed[..count].iter().fold(0, |p, b| p ^ (b - b'0'));
        }
        let n = lengths[level - 1];
        if count <= n {
            parity(seed, lengths, level - 1, count)
        } else {
            let rest = count - n - 1;
            parity(seed, lengths, level - 1, n - rest) ^ (rest % 2) as u8
        }
    }
    let block = 1usize << size.trailing_zeros();
    (0..size)
        .step_by(block)
        .map(|i| {
            (b'0'
                + (parity(seed, &lengths, lengths.len() - 1, i)
                    ^ parity(seed, &lengths, lengths.len() - 1, i + block)
                    ^ u8::from(block > 1))) as char
        })
        .collect()
}
fn main() {
    assert_eq!(solve("10000", 20), "01100");
    assert_eq!(solve("1", 3), "100");
    println!(
        "Rust: {}",
        solve(
            &fs::read_to_string("../input.txt").unwrap(),
            if env::current_dir().unwrap().ends_with("02") {
                35651584
            } else {
                272
            }
        )
    );
}
