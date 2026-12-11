use std::fs;

fn max_joltage(bank: &str, width: usize) -> i64 {
    let bank = bank.as_bytes();
    assert!(
        (1..=12).contains(&width)
            && bank.len() >= width
            && bank.iter().all(|c| (b'1'..=b'9').contains(c)),
        "Expected enough batteries, each rated 1 through 9"
    );
    let (mut start, mut value) = (0, 0);
    for remaining in (1..=width).rev() {
        let mut best = start;
        for index in start + 1..=bank.len() - remaining {
            if bank[index] > bank[best] {
                best = index;
            }
        }
        value = value * 10 + i64::from(bank[best] - b'0');
        start = best + 1;
    }
    value
}

fn total_joltage(source: &str, width: usize) -> i64 {
    source
        .trim_end_matches(['\r', '\n'])
        .split('\n')
        .fold(0_i64, |total, bank| {
            total
                .checked_add(max_joltage(bank.trim_end_matches('\r'), width))
                .expect("Joltage sum overflow")
        })
}

fn main() {
    assert_eq!(max_joltage("123456789123", 2), 93);
    assert_eq!(max_joltage("9123456789123", 12), 923456789123);
    assert_eq!(max_joltage("111111111119", 12), 111111111119);
    assert_eq!(max_joltage("999999999999", 12), 999999999999);
    let example = "123456789123\n9123456789123\n111111111119";
    assert_eq!(total_joltage(example, 2), 211);
    assert_eq!(total_joltage(example, 12), 1158024689365);
    println!(
        "Rust: {}",
        total_joltage(&fs::read_to_string("../input.txt").unwrap(), 12)
    );
}
