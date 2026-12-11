use std::collections::{HashMap, HashSet};
const DIRECTIONS: [(i32, i32); 6] = [(1, 0), (-1, 0), (1, -1), (0, -1), (0, 1), (-1, 1)];
fn tiles(source: &str, days: usize) -> usize {
    assert!(!source.trim().is_empty());
    let mut black = HashSet::new();
    for line in source.lines() {
        assert!(!line.is_empty());
        let mut x = 0;
        let mut y = 0;
        let mut chars = line.bytes();
        while let Some(c) = chars.next() {
            let direction = match c {
                b'e' => 0,
                b'w' => 1,
                b'n' => match chars.next() {
                    Some(b'e') => 2,
                    Some(b'w') => 3,
                    _ => panic!("Invalid direction"),
                },
                b's' => match chars.next() {
                    Some(b'e') => 4,
                    Some(b'w') => 5,
                    _ => panic!("Invalid direction"),
                },
                _ => panic!("Invalid direction"),
            };
            x += DIRECTIONS[direction].0;
            y += DIRECTIONS[direction].1;
        }
        if !black.insert((x, y)) {
            black.remove(&(x, y));
        }
    }
    for _ in 0..days {
        let mut counts = HashMap::new();
        for &(x, y) in &black {
            for (dx, dy) in DIRECTIONS {
                *counts.entry((x + dx, y + dy)).or_insert(0u8) += 1;
            }
        }
        black = counts
            .into_iter()
            .filter(|(tile, n)| *n == 2 || (*n == 1 && black.contains(tile)))
            .map(|(tile, _)| tile)
            .collect();
    }
    black.len()
}
pub fn solve(source: &str, part: u8) -> String {
    tiles(source, if part == 2 { 100 } else { 0 }).to_string()
}
pub fn check() {
    assert_eq!(tiles("esew\nnwwswee", 0), 2);
    assert_eq!(tiles("e\ne", 0), 0);
    assert_eq!(tiles("e\nw", 1), 1);
    assert_eq!(tiles("e", 1), 0);
}
