use std::collections::{HashMap, VecDeque};
fn best(
    node: usize,
    time: i32,
    mask: u32,
    dist: &[Vec<i32>],
    rates: &[i32],
    memo: &mut HashMap<(usize, i32, u32), i32>,
) -> i32 {
    let key = (node, time, mask);
    if let Some(&v) = memo.get(&key) {
        return v;
    }
    let mut result = 0;
    for i in 0..rates.len() {
        let left = time - dist[node][i] - 1;
        if mask & (1 << i) != 0 && left > 0 {
            result =
                result.max(rates[i] * left + best(i, left, mask ^ (1 << i), dist, rates, memo));
        }
    }
    memo.insert(key, result);
    result
}
pub fn solve(s: &str, part: u8) -> String {
    let mut graph = HashMap::<String, Vec<String>>::new();
    let mut flow = HashMap::<String, i32>::new();
    for l in s.lines() {
        let (a, b) = l.split_once("; ").unwrap();
        let w: Vec<_> = a.split_whitespace().collect();
        assert_eq!(w[0], "Valve");
        let rate = w[4].strip_prefix("rate=").unwrap().parse().unwrap();
        let ns = b
            .strip_prefix("tunnels lead to valves ")
            .or_else(|| b.strip_prefix("tunnel leads to valve "))
            .unwrap();
        graph.insert(
            w[1].to_string(),
            ns.split(", ").map(str::to_string).collect(),
        );
        flow.insert(w[1].to_string(), rate);
    }
    let mut valves: Vec<_> = flow
        .iter()
        .filter(|(_, r)| **r > 0)
        .map(|(v, _)| v.clone())
        .collect();
    valves.sort();
    let rates: Vec<_> = valves.iter().map(|v| flow[v]).collect();
    let n = valves.len();
    assert!(n <= 24, "too many useful valves for subset DP");
    valves.push("AA".to_string());
    let mut distances = vec![vec![1000000; n]; n + 1];
    for (i, start) in valves.iter().enumerate() {
        let mut d = HashMap::from([(start.clone(), 0)]);
        let mut q = VecDeque::from([start.clone()]);
        while let Some(v) = q.pop_front() {
            for u in &graph[&v] {
                if !d.contains_key(u) {
                    d.insert(u.clone(), d[&v] + 1);
                    q.push_back(u.clone());
                }
            }
        }
        for j in 0..n {
            distances[i][j] = *d.get(&valves[j]).unwrap_or(&1000000);
        }
    }
    let mut memo = HashMap::new();
    let mask = (1u32 << n) - 1;
    if part == 1 {
        best(n, 30, mask, &distances, &rates, &mut memo)
    } else {
        (0..=mask)
            .map(|m| {
                best(n, 26, m, &distances, &rates, &mut memo)
                    + best(n, 26, mask ^ m, &distances, &rates, &mut memo)
            })
            .max()
            .unwrap()
    }
    .to_string()
}
