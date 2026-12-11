use std::collections::HashMap;

const SAMPLE: &str = "[.##.] (3) (1,3) (2) (2,3) (0,2) (0,1) {3,5,4,7}\n[...#.] (0,2,3,4) (2,3) (0,4) (0,1,2) (1,2,3,4) {7,5,12,7,2}\n[.###.#] (0,1,2,3,4) (0,3,4) (0,1,2,4,5) (1,2) {10,11,11,5,10,5}";
struct Machine {
    lights: Vec<i64>,
    buttons: Vec<Vec<i64>>,
    target: Vec<i64>,
}

fn numbers(token: &str, left: char, right: char) -> Vec<i64> {
    let body = token
        .strip_prefix(left)
        .and_then(|s| s.strip_suffix(right))
        .expect("invalid brackets");
    body.split(',')
        .map(|s| {
            assert!(
                !s.is_empty() && s.bytes().all(|c| c.is_ascii_digit()),
                "invalid number"
            );
            s.parse().expect("integer overflow")
        })
        .collect()
}
fn parse(line: &str) -> Machine {
    let tokens: Vec<_> = line.split_whitespace().collect();
    assert!((3..=22).contains(&tokens.len()), "expected 1..20 buttons");
    let diagram = tokens[0]
        .strip_prefix('[')
        .and_then(|s| s.strip_suffix(']'))
        .expect("invalid diagram");
    assert!(
        (1..=60).contains(&diagram.len()) && diagram.bytes().all(|c| c == b'.' || c == b'#'),
        "invalid lights"
    );
    let lights: Vec<_> = diagram.bytes().map(|c| i64::from(c == b'#')).collect();
    let buttons = tokens[1..tokens.len() - 1]
        .iter()
        .map(|t| {
            let indexes = numbers(t, '(', ')');
            assert!(
                indexes.iter().all(|&i| i < lights.len() as i64),
                "button index bound"
            );
            let mut unique = indexes.clone();
            unique.sort_unstable();
            unique.dedup();
            assert_eq!(unique.len(), indexes.len(), "duplicate index");
            (0..lights.len())
                .map(|i| i64::from(indexes.contains(&(i as i64))))
                .collect()
        })
        .collect();
    let target = numbers(tokens.last().unwrap(), '{', '}');
    assert!(
        target.len() == lights.len() && target.iter().all(|&v| v <= 1_000_000_000),
        "joltage dimensions or bounds"
    );
    Machine {
        lights,
        buttons,
        target,
    }
}
fn parity(state: &[i64]) -> Vec<i64> {
    state.iter().map(|v| v % 2).collect()
}
type Groups = HashMap<Vec<i64>, Vec<(Vec<i64>, i64)>>;
fn search(target: Vec<i64>, groups: &Groups, memo: &mut HashMap<Vec<i64>, i64>) -> i64 {
    if target.iter().all(|&v| v == 0) {
        return 0;
    }
    if let Some(&v) = memo.get(&target) {
        return v;
    }
    let mut best = -1;
    if let Some(options) = groups.get(&parity(&target)) {
        for (state, cost) in options {
            if state.iter().zip(&target).any(|(s, t)| s > t) {
                continue;
            }
            let remainder = target.iter().zip(state).map(|(t, s)| (t - s) / 2).collect();
            let rest = search(remainder, groups, memo);
            if rest >= 0 {
                let candidate = cost + 2 * rest;
                if best < 0 || candidate < best {
                    best = candidate;
                }
            }
        }
    }
    memo.insert(target, best);
    best
}
fn minimum(machine: Machine, joltage: bool) -> i64 {
    // shortcut: subsets are exponential in buttons, use another exact search above 20.
    let mut states = HashMap::from([(vec![0; machine.lights.len()], 0i64)]);
    for button in &machine.buttons {
        let old = states.clone();
        for (state, cost) in old {
            let next: Vec<_> = state.iter().zip(button).map(|(a, b)| a + b).collect();
            states
                .entry(next)
                .and_modify(|v| *v = (*v).min(cost + 1))
                .or_insert(cost + 1);
        }
    }
    let mut groups = Groups::new();
    for (state, cost) in states {
        groups
            .entry(parity(&state))
            .or_default()
            .push((state, cost));
    }
    if joltage {
        search(machine.target, &groups, &mut HashMap::new())
    } else {
        groups
            .get(&machine.lights)
            .and_then(|v| v.iter().map(|p| p.1).min())
            .unwrap_or(-1)
    }
}
pub fn solve(source: &str, joltage: bool) -> i64 {
    let lines: Vec<_> = source.trim().lines().collect();
    assert!((1..=10000).contains(&lines.len()), "machine count bound");
    lines
        .iter()
        .map(|line| {
            let result = minimum(parse(line), joltage);
            assert!(result >= 0, "infeasible machine");
            result
        })
        .sum()
}
pub fn self_test() {
    assert_eq!((solve(SAMPLE, false), solve(SAMPLE, true)), (7, 33));
    assert_eq!(
        solve("[##] (0) (1) (0,1) {1000000000,1000000000}", true),
        1000000000
    );
    assert_eq!(solve("[.] (0) (0) {0}", true), 0);
    assert_eq!(minimum(parse("[##] (0,1) {1,2}"), true), -1);
    assert_eq!(minimum(parse("[.#] (0) {0,0}"), false), -1);
    assert_eq!(solve("[#] (0) (0) (0) {7}", true), 7);
}
