use std::collections::{HashMap, HashSet};
pub fn solve(source: &str, ratings: bool) -> u64 {
    let rows: Vec<_> = source.lines().collect();
    assert!(!rows.is_empty() && !rows[0].is_empty());
    assert!(rows
        .iter()
        .all(|r| r.len() == rows[0].len() && r.bytes().all(|c| c.is_ascii_digit())));
    let mut grid = HashMap::new();
    for (y, row) in rows.iter().enumerate() {
        for (x, c) in row.bytes().enumerate() {
            grid.insert((x as i32, y as i32), c - b'0');
        }
    }
    let mut ends: HashMap<(i32, i32), HashSet<(i32, i32)>> = HashMap::new();
    let mut paths = HashMap::new();
    for h in (0..=9).rev() {
        for (&p, &v) in &grid {
            if v != h {
                continue;
            }
            let mut e = HashSet::new();
            let mut n = 0;
            if h == 9 {
                e.insert(p);
                n = 1;
            } else {
                for (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)] {
                    let q = (p.0 + dx, p.1 + dy);
                    if grid.get(&q) == Some(&(h + 1)) {
                        e.extend(&ends[&q]);
                        n += paths[&q];
                    }
                }
            }
            ends.insert(p, e);
            paths.insert(p, n);
        }
    }
    grid.iter()
        .filter(|(_, h)| **h == 0)
        .map(|(p, _)| {
            if ratings {
                paths[p]
            } else {
                ends[p].len() as u64
            }
        })
        .sum()
}
fn main() {
    assert_eq!(solve("0123456789", false), 1);
    assert_eq!(solve("0123456789", true), 1);
    assert_eq!(solve("000", false), 0);
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap(), false)
    );
}
