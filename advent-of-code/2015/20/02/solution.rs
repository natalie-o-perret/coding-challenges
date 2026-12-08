use std::convert::TryFrom;
use std::fs;

fn parse(text: &str) -> u64 {
    let text = text.trim();
    assert!(
        !text.is_empty() && text.bytes().all(|c| c.is_ascii_digit()),
        "Expected one positive integer"
    );
    let value = text.parse().expect("Target exceeds u64 capacity");
    assert!(value > 0, "Target must be positive");
    value
}

fn sieve(limit: usize, factor: u64, cap: usize) -> Vec<u64> {
    let mut houses = vec![0u64; limit.checked_add(1).expect("Sieve exceeds array capacity")];
    for elf in 1..=limit {
        let last = if cap == 0 {
            limit
        } else {
            limit.min(elf.saturating_mul(cap))
        };
        for house in (elf..=last).step_by(elf) {
            houses[house] = houses[house].saturating_add(factor.saturating_mul(elf as u64));
        }
    }
    houses
}

fn solve(target: u64, factor: u64, cap: usize) -> usize {
    assert!(target > 0, "Target must be positive");
    // The house's own elf guarantees a result within this bound.
    let bound = usize::try_from((target - 1) / factor + 1).expect("Sieve exceeds array capacity");
    sieve(bound, factor, cap)
        .iter()
        .position(|&n| n >= target)
        .unwrap()
}

fn main() {
    assert_eq!(solve(150, 10, 0), 8);
    assert_eq!(solve(150, 11, 50), 8);
    for (factor, cap) in [(10, 0), (11, 50)] {
        let houses = sieve(100, factor, cap);
        for house in 1..=100 {
            let expected: u64 = (1..=house)
                .filter(|&elf| house % elf == 0 && (cap == 0 || house / elf <= cap))
                .map(|elf| elf as u64 * factor)
                .sum();
            assert_eq!(houses[house], expected);
        }
        for target in [1, factor, factor + 1, 149, 150, 151, 910, 1001] {
            assert_eq!(
                solve(target, factor, cap),
                houses.iter().position(|&n| n >= target).unwrap()
            );
        }
    }
    assert_eq!(sieve(51, 11, 50)[51], 781);
    assert_eq!(sieve(50, 11, 50)[50], 1023);
    assert_eq!(sieve(36, 10, 0)[36], 910);
    println!(
        "Rust: {}",
        solve(
            parse(&fs::read_to_string("../input.txt").expect("Cannot read input")),
            11,
            50
        )
    );
}
