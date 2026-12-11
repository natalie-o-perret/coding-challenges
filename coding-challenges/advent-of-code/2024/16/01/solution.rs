use std::cmp::Reverse;
use std::collections::{BinaryHeap, HashMap, HashSet};
type State = (i32, i32, usize);
fn distances(cells: &HashSet<(i32, i32)>, seeds: Vec<State>, reverse: bool) -> HashMap<State, i64> {
    let mut dist = HashMap::new();
    let mut heap = BinaryHeap::new();
    for state in seeds {
        dist.insert(state, 0);
        heap.push(Reverse((0, state)));
    }
    while let Some(Reverse((score, (x, y, d)))) = heap.pop() {
        if dist[&(x, y, d)] != score {
            continue;
        }
        let (dx, dy) = [(1, 0), (0, 1), (-1, 0), (0, -1)][d];
        let sign = if reverse { -1 } else { 1 };
        for (next, cost) in [
            ((x, y, (d + 1) % 4), 1000),
            ((x, y, (d + 3) % 4), 1000),
            ((x + sign * dx, y + sign * dy, d), 1),
        ] {
            if cells.contains(&(next.0, next.1))
                && score + cost < *dist.get(&next).unwrap_or(&i64::MAX)
            {
                dist.insert(next, score + cost);
                heap.push(Reverse((score + cost, next)));
            }
        }
    }
    dist
}
pub fn solve(source: &str, tiles: bool) -> i64 {
    let rows: Vec<_> = source.lines().collect();
    assert!(!rows.is_empty() && !rows[0].is_empty());
    let mut cells = HashSet::new();
    let mut starts = Vec::new();
    let mut ends = Vec::new();
    for (y, row) in rows.iter().enumerate() {
        assert_eq!(row.len(), rows[0].len());
        for (x, c) in row.bytes().enumerate() {
            assert!(b"#.SE".contains(&c));
            let p = (x as i32, y as i32);
            if c != b'#' {
                cells.insert(p);
            }
            if c == b'S' {
                starts.push(p);
            }
            if c == b'E' {
                ends.push(p);
            }
        }
    }
    assert!(starts.len() == 1 && ends.len() == 1);
    let start = starts[0];
    let end = ends[0];
    let forward = distances(&cells, vec![(start.0, start.1, 0)], false);
    let best = (0..4)
        .filter_map(|d| forward.get(&(end.0, end.1, d)))
        .min()
        .copied()
        .expect("No route");
    if !tiles {
        return best;
    }
    let backward = distances(&cells, (0..4).map(|d| (end.0, end.1, d)).collect(), true);
    forward
        .iter()
        .filter(|(s, n)| backward.get(s).is_some_and(|b| **n + b == best))
        .map(|(s, _)| (s.0, s.1))
        .collect::<HashSet<_>>()
        .len() as i64
}
fn main() {
    assert_eq!(solve("#####\n#S.E#\n#####", false), 2);
    assert_eq!(solve("#####\n#E.S#\n#####", false), 2002);
    assert_eq!(
        solve("#######\n#.....#\n#S#.#E#\n#.....#\n#######", true),
        12
    );
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap(), false)
    );
}
