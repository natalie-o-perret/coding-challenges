use std::collections::{HashMap, HashSet};
pub fn solve(source: &str, sides: bool) -> u64 {
    let rows: Vec<_> = source.lines().collect();
    assert!(
        !rows.is_empty()
            && !rows[0].is_empty()
            && rows
                .iter()
                .all(|r| r.len() == rows[0].len() && r.is_ascii())
    );
    let mut grid = HashMap::new();
    for (y, row) in rows.iter().enumerate() {
        for (x, c) in row.bytes().enumerate() {
            grid.insert((x as i32, y as i32), c);
        }
    }
    let mut unseen: HashSet<_> = grid.keys().copied().collect();
    let mut total = 0;
    while let Some(&seed) = unseen.iter().next() {
        unseen.remove(&seed);
        let mut region = HashSet::from([seed]);
        let mut todo = vec![seed];
        while let Some((x, y)) = todo.pop() {
            for (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)] {
                let q = (x + dx, y + dy);
                if unseen.contains(&q) && grid[&q] == grid[&seed] {
                    unseen.remove(&q);
                    region.insert(q);
                    todo.push(q);
                }
            }
        }
        let (mut edges, mut corners) = (0, 0);
        for &(x, y) in &region {
            for (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)] {
                if !region.contains(&(x + dx, y + dy)) {
                    edges += 1;
                }
            }
            for dx in [-1, 1] {
                for dy in [-1, 1] {
                    let a = region.contains(&(x + dx, y));
                    let b = region.contains(&(x, y + dy));
                    if (!a && !b) || (a && b && !region.contains(&(x + dx, y + dy))) {
                        corners += 1;
                    }
                }
            }
        }
        total += region.len() as u64 * if sides { corners } else { edges };
    }
    total
}
fn main() {
    assert_eq!(solve("AAAA\nBBCD\nBBCC\nEEEC", false), 140);
    assert_eq!(solve("AAAA\nBBCD\nBBCC\nEEEC", true), 80);
    assert_eq!(solve("AAA\nABA\nAAA", true), 68);
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap(), false)
    );
}
