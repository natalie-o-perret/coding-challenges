use std::collections::{HashSet, VecDeque};
struct Node {
    x: u32,
    y: u32,
    size: u64,
    used: u64,
}
fn solve(source: &str, transfer: bool) -> usize {
    let mut nodes: Vec<Node> = Vec::new();
    for line in source
        .lines()
        .map(str::trim)
        .filter(|s| !s.is_empty() && !s.starts_with("root@") && !s.starts_with("Filesystem"))
    {
        let t: Vec<_> = line.split_whitespace().collect();
        assert_eq!(t.len(), 5);
        let (x, y) = t[0]
            .strip_prefix("/dev/grid/node-x")
            .unwrap()
            .split_once("-y")
            .unwrap();
        let (x, y) = (x.parse().unwrap(), y.parse().unwrap());
        let size: u64 = t[1].strip_suffix('T').unwrap().parse().unwrap();
        let used: u64 = t[2].strip_suffix('T').unwrap().parse().unwrap();
        let avail: u64 = t[3].strip_suffix('T').unwrap().parse().unwrap();
        let percent: u64 = t[4].strip_suffix('%').unwrap().parse().unwrap();
        assert!(
            size > 0
                && used <= size
                && avail == size - used
                && percent <= 100
                && !nodes.iter().any(|n| n.x == x && n.y == y)
        );
        nodes.push(Node { x, y, size, used });
    }
    let n = nodes.len();
    let target = nodes
        .iter()
        .position(|v| v.x == 0 && v.y == 0)
        .expect("Missing origin");
    let initial: Vec<u64> = nodes.iter().map(|v| v.used).collect();
    if !transfer {
        return (0..n)
            .map(|a| {
                (0..n)
                    .filter(|&b| {
                        a != b && initial[a] > 0 && initial[a] <= nodes[b].size - initial[b]
                    })
                    .count()
            })
            .sum();
    }
    let goal = (0..n)
        .filter(|&i| nodes[i].y == 0)
        .max_by_key(|&i| nodes[i].x)
        .unwrap();
    assert!(initial[goal] > 0);
    let adj: Vec<Vec<usize>> = (0..n)
        .map(|a| {
            (0..n)
                .filter(|&b| {
                    u64::from(nodes[a].x.abs_diff(nodes[b].x))
                        + u64::from(nodes[a].y.abs_diff(nodes[b].y))
                        == 1
                })
                .collect()
        })
        .collect();
    let floor = nodes.iter().map(|v| v.size).min().unwrap();
    let open: Vec<bool> = initial.iter().map(|&u| u <= floor).collect();
    let empty: Vec<usize> = (0..n).filter(|&i| initial[i] == 0).collect();
    let mut positive: Vec<u64> = (0..n)
        .filter(|&i| open[i] && initial[i] > 0)
        .map(|i| initial[i])
        .collect();
    positive.sort_unstable();
    let max_size = (0..n)
        .filter(|&i| open[i])
        .map(|i| nodes[i].size)
        .max()
        .unwrap_or(0);
    let fast = empty.len() == 1
        && open[goal]
        && open[target]
        && !positive.is_empty()
        && (positive.len() < 2 || positive[0] > max_size.saturating_sub(positive[1]))
        && (0..n).filter(|&i| !open[i]).all(|w| {
            initial[w] > max_size
                && nodes[w].size - initial[w] < positive[0]
                && adj[w]
                    .iter()
                    .filter(|&&v| !open[v])
                    .all(|&v| initial[w] > nodes[v].size - initial[v])
        });
    if fast {
        let mut q = VecDeque::from([(empty[0], goal, 0)]);
        let mut seen = HashSet::from([(empty[0], goal)]);
        while let Some((hole, g, d)) = q.pop_front() {
            if g == target {
                return d;
            }
            for &a in &adj[hole] {
                if open[a] {
                    let next = (a, if a == g { hole } else { g });
                    if seen.insert(next) {
                        q.push_back((next.0, next.1, d + 1));
                    }
                }
            }
        }
    } else {
        let mut seen = HashSet::from([(initial.clone(), goal)]);
        let mut q = VecDeque::from([(initial, goal, 0)]);
        while let Some((u, g, d)) = q.pop_front() {
            if g == target {
                return d;
            }
            for a in 0..n {
                if u[a] == 0 {
                    continue;
                }
                for &b in &adj[a] {
                    if u[a] <= nodes[b].size - u[b] {
                        let mut v = u.clone();
                        v[b] += v[a];
                        v[a] = 0;
                        let goal = if a == g { b } else { g };
                        if seen.insert((v.clone(), goal)) {
                            q.push_back((v, goal, d + 1));
                        }
                    }
                }
            }
        }
    }
    panic!("Goal data cannot reach origin")
}
fn main() {
    let sample = "/dev/grid/node-x0-y0 10T 0T 10T 0%\n/dev/grid/node-x1-y0 10T 6T 4T 60%";
    assert_eq!(solve(sample, false), 1);
    assert_eq!(solve(sample, true), 1);
    assert_eq!(
        solve(
            "/dev/grid/node-x0-y0 10T 3T 7T 30%\n/dev/grid/node-x1-y0 10T 6T 4T 60%",
            true
        ),
        1
    );
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap(), false)
    );
}
