use std::collections::{BTreeMap, BTreeSet};

fn solve(source: &str, workers: usize, base: u64) -> Result<(String, u64), String> {
    if workers == 0 {
        return Err("No workers".into());
    }
    let mut edges = BTreeMap::<u8, BTreeSet<u8>>::new();
    for line in source.lines() {
        let b = line.as_bytes();
        if b.len() != 48
            || !b[5].is_ascii_uppercase()
            || !b[36].is_ascii_uppercase()
            || line
                != format!(
                    "Step {} must be finished before step {} can begin.",
                    b[5] as char, b[36] as char
                )
        {
            return Err("Invalid dependency".into());
        }
        edges.entry(b[5]).or_default();
        edges.entry(b[36]).or_default().insert(b[5]);
    }
    let mut done = BTreeSet::new();
    let mut active = BTreeMap::new();
    let (mut order, mut time) = (String::new(), 0u64);
    while done.len() < edges.len() {
        for (&n, deps) in &edges {
            if active.len() < workers
                && !done.contains(&n)
                && !active.contains_key(&n)
                && deps.is_subset(&done)
            {
                let end = time
                    .checked_add(base)
                    .and_then(|v| v.checked_add((n - b'A' + 1) as u64))
                    .ok_or("Time overflow")?;
                active.insert(n, end);
            }
        }
        time = *active.values().min().ok_or("Dependency cycle")?;
        let finished: Vec<u8> = active
            .iter()
            .filter(|(_, t)| **t == time)
            .map(|(&n, _)| n)
            .collect();
        for n in finished {
            active.remove(&n);
            done.insert(n);
            order.push(n as char);
        }
    }
    Ok((order, time))
}

fn checks() {
    let sample = ["CA", "CF", "AB", "AD", "BE", "DE", "FE"]
        .map(|s| {
            format!(
                "Step {} must be finished before step {} can begin.",
                s.as_bytes()[0] as char,
                s.as_bytes()[1] as char
            )
        })
        .join("\n");
    assert_eq!(solve(&sample, 1, 0).unwrap().0, "CABDFE");
    assert_eq!(solve(&sample, 2, 0).unwrap().1, 15);
    let simultaneous = "Step A must be finished before step D can begin.\nStep B must be finished before step C can begin.\nStep D must be finished before step E can begin.\nStep C must be finished before step E can begin.";
    assert_eq!(solve(simultaneous, 2, 0).unwrap().1, 10);
    assert!(solve("Step A must be finished before step A can begin.", 1, 0).is_err());
    assert!(solve("bad", 1, 0).is_err());
}
fn main() {
    checks();
    let input = std::fs::read_to_string("../input.txt").unwrap();
    println!("Rust: {}", solve(&input, 1, 0).unwrap().0);
}
