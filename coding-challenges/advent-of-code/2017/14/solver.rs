#[path = "../common/knot.rs"]
mod knot;
use std::collections::HashSet;

pub fn region_count(cells: &[usize]) -> i64 {
    let mut remaining: HashSet<_> = cells.iter().copied().collect();
    let mut groups = 0;
    while let Some(&first) = remaining.iter().next() {
        remaining.remove(&first);
        let mut pending = vec![first];
        groups += 1;
        while let Some(n) = pending.pop() {
            let mut neighbours = vec![n + 128];
            if n >= 128 {
                neighbours.push(n - 128);
            }
            if n % 128 > 0 {
                neighbours.push(n - 1);
            }
            if n % 128 < 127 {
                neighbours.push(n + 1);
            }
            for other in neighbours {
                if remaining.remove(&other) {
                    pending.push(other);
                }
            }
        }
    }
    groups
}
pub fn solve(source: &str, part: usize) -> i64 {
    let key = source.trim_end_matches(['\r', '\n']);
    assert!(!key.is_empty() && !key.contains(['\r', '\n']));
    let mut cells = vec![];
    for y in 0..128 {
        for (i, byte) in knot::hash(&format!("{key}-{y}")).iter().enumerate() {
            for bit in 0..8 {
                if byte & (128 >> bit) != 0 {
                    cells.push(y * 128 + i * 8 + bit);
                }
            }
        }
    }
    if part == 1 {
        cells.len() as i64
    } else {
        region_count(&cells)
    }
}
