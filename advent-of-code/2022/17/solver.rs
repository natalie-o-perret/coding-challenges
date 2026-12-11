use std::collections::{HashMap, HashSet};
pub fn tower(s: &str, count: u64) -> u64 {
    let jets = s.trim().as_bytes();
    assert!(!jets.is_empty() && jets.iter().all(|c| *c == b'<' || *c == b'>'));
    let shapes: Vec<Vec<(i32, i32)>> = vec![
        vec![(0, 0), (1, 0), (2, 0), (3, 0)],
        vec![(1, 0), (0, 1), (1, 1), (2, 1), (1, 2)],
        vec![(0, 0), (1, 0), (2, 0), (2, 1), (2, 2)],
        vec![(0, 0), (0, 1), (0, 2), (0, 3)],
        vec![(0, 0), (1, 0), (0, 1), (1, 1)],
    ];
    let mut occupied = HashSet::new();
    let (mut top, mut jet, mut rock, mut extra) = (0i32, 0usize, 0u64, 0u64);
    let (mut window, mut skipped) = (64i32, false);
    let mut queries = Vec::new();
    let mut seen = HashMap::new();
    while rock < count {
        let shape = &shapes[(rock % 5) as usize];
        let (mut x, mut y) = (2, top + 4);
        let mut lowest_query = y;
        loop {
            // Every shape starts at local y=0, so this bounds both collision probes.
            lowest_query = lowest_query.min(y - 1);
            let fits = |a: i32, b: i32| {
                shape.iter().all(|&(dx, dy)| {
                    (0..7).contains(&(a + dx))
                        && b + dy > 0
                        && !occupied.contains(&(a + dx, b + dy))
                })
            };
            let dx = if jets[jet] == b'<' { -1 } else { 1 };
            jet = (jet + 1) % jets.len();
            if fits(x + dx, y) {
                x += dx;
            }
            if fits(x, y - 1) {
                y -= 1;
            } else {
                for &(dx, dy) in shape {
                    occupied.insert((x + dx, y + dy));
                    top = top.max(y + dy);
                }
                break;
            }
        }
        rock += 1;
        if skipped {
            continue;
        }
        queries.push(lowest_query);
        if top < window {
            continue;
        }
        let profile: Vec<u8> = (top - window + 1..=top)
            .map(|y| {
                (0..7)
                    .filter(|&x| occupied.contains(&(x, y)))
                    .fold(0, |row, x| row | (1 << x))
            })
            .collect();
        let key = (rock % 5, jet, profile);
        if let Some(&(previous, height, first_query)) = seen.get(&key) {
            // No query below the matching window makes each future period a translation.
            if *queries[first_query..].iter().min().unwrap() > height - window {
                let repeats = (count - rock) / (rock - previous);
                rock += repeats * (rock - previous);
                extra += repeats * (top - height) as u64;
                skipped = true;
            } else {
                window = window.checked_mul(2).unwrap();
                seen.clear();
                queries.clear();
            }
        } else {
            seen.insert(key, (rock, top, queries.len()));
        }
    }
    top as u64 + extra
}
pub fn solve(s: &str, part: u8) -> String {
    tower(s, if part == 1 { 2022 } else { 1000000000000 }).to_string()
}
