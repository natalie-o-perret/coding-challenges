use std::collections::{HashMap, HashSet};
pub fn solve(source: &str, part: usize) -> i64 {
    let mut graph: HashMap<u64, HashSet<u64>> = HashMap::new();
    for line in source.trim().lines() {
        let (a, bs) = line.trim().split_once(" <-> ").expect("invalid edge");
        let a: u64 = a.parse().unwrap();
        for b in bs.split(", ").map(|s| s.parse::<u64>().unwrap()) {
            graph.entry(a).or_default().insert(b);
            graph.entry(b).or_default().insert(a);
        }
    }
    assert!(graph.contains_key(&0));
    let mut unseen: HashSet<_> = graph.keys().copied().collect();
    let (mut groups, mut zero) = (0, 0);
    while let Some(&root) = unseen.iter().next() {
        let mut pending = vec![root];
        let mut seen = HashSet::new();
        while let Some(node) = pending.pop() {
            if seen.insert(node) {
                pending.extend(graph[&node].iter().copied());
            }
        }
        if seen.contains(&0) {
            zero = seen.len() as i64;
        }
        unseen.retain(|n| !seen.contains(n));
        groups += 1;
    }
    if part == 1 {
        zero
    } else {
        groups
    }
}
