use std::collections::{HashMap, HashSet};
pub fn solve(source: &str, dimensions: usize, cycles: usize) -> usize {
    assert!(dimensions == 3 || dimensions == 4);
    let rows: Vec<_> = source.trim().lines().collect();
    assert!(!rows.is_empty() && !rows[0].is_empty());
    assert!(rows
        .iter()
        .all(|r| r.len() == rows[0].len() && r.bytes().all(|c| b".#".contains(&c))));
    let mut active = HashSet::new();
    for (y, row) in rows.iter().enumerate() {
        for (x, c) in row.bytes().enumerate() {
            if c == b'#' {
                active.insert([x as i32, y as i32, 0, 0]);
            }
        }
    }
    let mut offsets = Vec::new();
    for a in -1..=1 {
        for b in -1..=1 {
            for c in -1..=1 {
                for d in if dimensions == 3 { 0..=0 } else { -1..=1 } {
                    if [a, b, c, d] != [0; 4] {
                        offsets.push([a, b, c, d]);
                    }
                }
            }
        }
    }
    for _ in 0..cycles {
        let mut counts = HashMap::new();
        for p in &active {
            for delta in &offsets {
                let q = std::array::from_fn::<_, 4, _>(|i| p[i].checked_add(delta[i]).unwrap());
                *counts.entry(q).or_insert(0u8) += 1;
            }
        }
        active = counts
            .into_iter()
            .filter_map(|(p, n)| {
                if n == 3 || (n == 2 && active.contains(&p)) {
                    Some(p)
                } else {
                    None
                }
            })
            .collect();
    }
    active.len()
}
pub fn check() {
    assert_eq!(solve(".#.\n..#\n###", 3, 6), 112);
    assert_eq!(solve(".#.\n..#\n###", 4, 6), 848);
    assert_eq!(solve("#", 4, 6), 0);
}
