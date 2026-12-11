use num_bigint::BigUint;
use num_traits::{One, Zero};
use std::collections::VecDeque;
struct Monkey {
    items: VecDeque<BigUint>,
    op: char,
    operand: Option<BigUint>,
    div: BigUint,
    yes: usize,
    no: usize,
}
pub fn business(s: &str, rounds: usize, relief: bool) -> String {
    let mut monkeys = Vec::new();
    let mut modulus = BigUint::one();
    for block in s.trim().split("\n\n") {
        let lines: Vec<_> = block.lines().map(str::trim).collect();
        assert_eq!(lines.len(), 6);
        assert_eq!(lines[0], format!("Monkey {}:", monkeys.len()));
        let items = lines[1]
            .strip_prefix("Starting items:")
            .unwrap()
            .split(',')
            .filter(|v| !v.trim().is_empty())
            .map(|v| v.trim().parse().unwrap())
            .collect();
        let op: Vec<_> = lines[2]
            .strip_prefix("Operation: new = old ")
            .unwrap()
            .split_whitespace()
            .collect();
        assert_eq!(op.len(), 2);
        let operation = op[0].chars().next().unwrap();
        assert!(operation == '+' || operation == '*');
        let operand = if op[1] == "old" {
            None
        } else {
            Some(op[1].parse().unwrap())
        };
        let div: BigUint = lines[3]
            .strip_prefix("Test: divisible by ")
            .unwrap()
            .parse()
            .unwrap();
        assert!(!div.is_zero());
        modulus *= &div;
        let yes = lines[4]
            .strip_prefix("If true: throw to monkey ")
            .unwrap()
            .parse()
            .unwrap();
        let no = lines[5]
            .strip_prefix("If false: throw to monkey ")
            .unwrap()
            .parse()
            .unwrap();
        monkeys.push(Monkey {
            items,
            op: operation,
            operand,
            div,
            yes,
            no,
        });
    }
    let mut counts = vec![0u64; monkeys.len()];
    for _ in 0..rounds {
        for i in 0..monkeys.len() {
            while let Some(old) = monkeys[i].items.pop_front() {
                let m = &monkeys[i];
                let arg = m.operand.as_ref().unwrap_or(&old);
                let mut value = if m.op == '+' { &old + arg } else { &old * arg };
                if relief {
                    value /= 3u32;
                } else {
                    value %= &modulus;
                }
                let target = if (&value % &m.div).is_zero() {
                    m.yes
                } else {
                    m.no
                };
                assert!(target < monkeys.len());
                monkeys[target].items.push_back(value);
                counts[i] += 1;
            }
        }
    }
    counts.sort_unstable();
    (BigUint::from(counts[counts.len() - 1]) * BigUint::from(counts[counts.len() - 2])).to_string()
}
pub fn solve(s: &str, part: u8) -> String {
    business(s, if part == 1 { 20 } else { 10000 }, part == 1)
}
