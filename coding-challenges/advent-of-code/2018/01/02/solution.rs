use std::collections::HashSet;

fn solve(source: &str) -> Option<i128> {
    let values: Vec<i128> = source
        .split_whitespace()
        .map(|s| s.parse().expect("invalid frequency"))
        .collect();
    assert!(!values.is_empty(), "empty frequency list");
    let mut total = 0i128;
    let mut prefixes = Vec::new();
    for &value in &values {
        prefixes.push(total);
        total = total.checked_add(value).expect("frequency overflow");
    }
    if total == 0 {
        let mut seen = HashSet::from([0i128]);
        let mut frequency = 0i128;
        for value in values {
            frequency = frequency.checked_add(value).expect("frequency overflow");
            if !seen.insert(frequency) {
                return Some(frequency);
            }
        }
        unreachable!();
    }
    let direction = total.signum();
    let step = total.checked_abs().expect("frequency overflow");
    // Only neighbouring prefix levels in a residue can give the earliest repeat.
    let mut rows: Vec<_> = prefixes
        .into_iter()
        .enumerate()
        .map(|(i, p)| {
            let value = p.checked_mul(direction).expect("frequency overflow");
            (value.rem_euclid(step), value, i)
        })
        .collect();
    rows.sort_unstable();
    let mut previous: Option<(i128, i128, usize)> = None;
    let mut best: Option<(i128, i128)> = None;
    for (residue, value, index) in rows {
        if let Some((r, old, first)) = previous {
            if r == residue {
                let time = if value == old {
                    index as i128
                } else {
                    value
                        .checked_sub(old)
                        .unwrap()
                        .checked_div(step)
                        .unwrap()
                        .checked_mul(values.len() as i128)
                        .unwrap()
                        .checked_add(first as i128)
                        .unwrap()
                };
                if best.is_none_or(|(t, _)| time < t) {
                    best = Some((time, value.checked_mul(direction).unwrap()));
                }
                if value == old {
                    continue;
                }
            }
        }
        previous = Some((residue, value, index));
    }
    best.map(|(_, answer)| answer)
}

fn main() {
    assert_eq!(solve("+1\n-2\n+3\n+1"), Some(2));
    assert_eq!(solve("+3\n+3\n+4\n-2\n-4"), Some(10));
    assert_eq!(solve("-3\n-3\n-4\n+2\n+4"), Some(-10));
    assert_eq!(solve("+1\n-1"), Some(0));
    assert_eq!(solve("+1000000000\n-999999999"), Some(1000000000));
    assert_eq!(solve("-1000000000\n+999999999"), Some(-1000000000));
    assert_eq!(solve("+1"), None);
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap()).expect("frequency never repeats")
    );
}
