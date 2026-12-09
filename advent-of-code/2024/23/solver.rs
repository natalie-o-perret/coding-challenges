use std::collections::{BTreeMap, BTreeSet};
fn search(g: &[Vec<bool>], r: &mut Vec<usize>, candidates: &[usize], best: &mut Vec<usize>) {
    if r.len() > best.len() || (r.len() == best.len() && *r < *best) {
        *best = r.clone();
    }
    for (i, &v) in candidates.iter().enumerate() {
        if r.len() + candidates.len() - i < best.len() {
            break;
        }
        let next: Vec<_> = candidates[i + 1..]
            .iter()
            .copied()
            .filter(|&w| g[v][w])
            .collect();
        r.push(v);
        search(g, r, &next, best);
        r.pop();
    }
}
pub fn solve(text: &str, part: u8) -> String {
    let mut edges = BTreeMap::<String, BTreeSet<String>>::new();
    for line in text.lines() {
        let (a, b) = line.trim().split_once('-').unwrap();
        assert!(!a.is_empty() && !b.is_empty() && a != b && !b.contains('-'));
        edges.entry(a.into()).or_default().insert(b.into());
        edges.entry(b.into()).or_default().insert(a.into());
    }
    let nodes: Vec<_> = edges.keys().cloned().collect();
    let n = nodes.len();
    let mut g = vec![vec![false; n]; n];
    for i in 0..n {
        for j in 0..n {
            g[i][j] = edges[&nodes[i]].contains(&nodes[j]);
        }
    }
    if part == 1 {
        let mut count = 0;
        for i in 0..n {
            for j in i + 1..n {
                for k in j + 1..n {
                    if g[i][j]
                        && g[i][k]
                        && g[j][k]
                        && [i, j, k].iter().any(|&v| nodes[v].starts_with('t'))
                    {
                        count += 1;
                    }
                }
            }
        }
        count.to_string()
    } else {
        let mut best = vec![];
        search(&g, &mut vec![], &(0..n).collect::<Vec<_>>(), &mut best);
        best.iter()
            .map(|&i| nodes[i].as_str())
            .collect::<Vec<_>>()
            .join(",")
    }
}
