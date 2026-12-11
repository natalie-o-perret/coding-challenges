use std::collections::{BTreeSet, HashMap, HashSet};
pub fn parse(text: &str) -> (BTreeSet<i128>, HashSet<u32>) {
    let mut lines = text.trim().lines();
    let initial = lines
        .next()
        .unwrap()
        .trim()
        .strip_prefix("initial state: ")
        .expect("Missing initial state");
    assert!(!initial.is_empty());
    let mut state = BTreeSet::new();
    for (i, c) in initial.chars().enumerate() {
        assert!(c == '.' || c == '#');
        if c == '#' {
            state.insert(i as i128);
        }
    }
    let mut rules = HashSet::new();
    let mut seen = HashSet::new();
    for line in lines.map(str::trim).filter(|s| !s.is_empty()) {
        let bytes = line.as_bytes();
        assert!(bytes.len() == 10 && &bytes[5..9] == b" => ");
        let mut mask = 0;
        for &c in &bytes[..5] {
            assert!(c == b'.' || c == b'#');
            mask = mask * 2 + u32::from(c == b'#');
        }
        assert!(seen.insert(mask), "Duplicate rule");
        assert!(bytes[9] == b'.' || bytes[9] == b'#');
        if bytes[9] == b'#' {
            rules.insert(mask);
        }
    }
    assert!(!rules.contains(&0), "Infinite plant background");
    (state, rules)
}
pub fn grow(initial: &BTreeSet<i128>, rules: &HashSet<u32>, target: i128) -> i128 {
    let mut state = initial.clone();
    let mut generation = 0;
    let mut seen: HashMap<Vec<i128>, (i128, i128)> = HashMap::new();
    while generation < target && !state.is_empty() {
        let origin = *state.first().unwrap();
        let shape: Vec<_> = state.iter().map(|x| x - origin).collect();
        if let Some(&(old_gen, old_origin)) = seen.get(&shape) {
            let count = (target - generation) / (generation - old_gen);
            if count > 0 {
                state = state
                    .iter()
                    .map(|x| x + count * (origin - old_origin))
                    .collect();
                generation += count * (generation - old_gen);
                seen.clear();
                continue;
            }
        }
        seen.insert(shape, (generation, origin));
        let mut next = BTreeSet::new();
        for i in origin - 2..=*state.last().unwrap() + 2 {
            let mut mask = 0;
            for d in -2..=2 {
                mask = mask * 2 + u32::from(state.contains(&(i + d)));
            }
            if rules.contains(&mask) {
                next.insert(i);
            }
        }
        state = next;
        generation += 1;
    }
    state.iter().sum()
}
pub fn checks() {
    assert_eq!(
        grow(&BTreeSet::from([0]), &HashSet::from([8]), 50_000_000_000),
        50_000_000_000
    );
    assert_eq!(
        grow(&BTreeSet::from([0]), &HashSet::from([2]), 50_000_000_000),
        -50_000_000_000
    );
    assert_eq!(grow(&BTreeSet::from([0]), &HashSet::new(), 20), 0);
    assert_eq!(
        grow(&BTreeSet::from([0]), &HashSet::from([2, 4, 6]), 20),
        -10
    );
    assert_eq!(
        grow(
            &BTreeSet::from([0]),
            &HashSet::from([2, 4, 6]),
            50_000_000_000
        ),
        -25_000_000_000
    );
}
