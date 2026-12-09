use std::fs;

fn mobius(mut number: u32) -> i128 {
    let mut sign = 1;
    let mut prime = 2;
    while prime * prime <= number {
        if number % prime == 0 {
            number /= prime;
            sign = -sign;
            if number % prime == 0 {
                return 0;
            }
        }
        prime += 1;
    }
    if number > 1 {
        -sign
    } else {
        sign
    }
}

fn endpoint(text: &str) -> i128 {
    assert!(
        !text.is_empty()
            && text.len() <= 18
            && text.as_bytes()[0] != b'0'
            && text.bytes().all(|c| c.is_ascii_digit()),
        "Expected a positive ID of at most 18 digits, without leading zeroes"
    );
    text.parse().unwrap()
}

fn invalid_sum(source: &str, any_repeats: bool) -> i128 {
    // shortcut: IDs have at most 18 digits, widen the bound and fixed-width peers for larger IDs.
    let mut ranges: Vec<_> = source
        .trim()
        .split(',')
        .map(|item| {
            let (low, high) = item.trim().split_once('-').expect("Invalid range");
            let (low, high) = (endpoint(low), endpoint(high));
            assert!(low <= high, "Reversed range");
            (low, high)
        })
        .collect();
    ranges.sort_unstable();
    let mut merged: Vec<(i128, i128)> = Vec::new();
    for (low, high) in ranges {
        if let Some(last) = merged.last_mut() {
            if low <= last.1 + 1 {
                last.1 = last.1.max(high);
                continue;
            }
        }
        merged.push((low, high));
    }
    let mut total = 0;
    for (low, high) in merged {
        for length in 2..=18 {
            for width in 1..=length / 2 {
                if length % width != 0 || (!any_repeats && length != 2 * width) {
                    continue;
                }
                // Mobius coefficients deduplicate IDs with several repeating periods.
                let coefficient = if any_repeats {
                    -mobius(length / width)
                } else {
                    1
                };
                let factor = (10_i128.pow(length) - 1) / (10_i128.pow(width) - 1);
                let first = 10_i128.pow(width - 1).max((low + factor - 1) / factor);
                let last = (10_i128.pow(width) - 1).min(high / factor);
                if first <= last {
                    total += coefficient * factor * (first + last) * (last - first + 1) / 2;
                }
            }
        }
    }
    total
}

fn main() {
    assert_eq!(invalid_sum("1-120", false), 495);
    assert_eq!(invalid_sum("1-120", true), 606);
    assert_eq!(invalid_sum("11-22,22-33", true), 66);
    assert_eq!(invalid_sum("121212-121212", false), 0);
    assert_eq!(invalid_sum("121212-121212", true), 121212);
    assert_eq!(invalid_sum("111111-111111", true), 111111);
    assert_eq!(invalid_sum("10000-10005", true), 0);
    assert_eq!(
        invalid_sum("999999999999999999-999999999999999999", true),
        999999999999999999
    );
    println!(
        "Rust: {}",
        invalid_sum(&fs::read_to_string("../input.txt").unwrap(), false)
    );
}
