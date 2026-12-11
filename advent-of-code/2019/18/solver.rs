use std::cmp::Reverse;
use std::collections::{BinaryHeap, HashMap, HashSet, VecDeque};
type Move = (usize, u32, usize);
fn reachable(grid: &[u8], w: usize, h: usize, start: usize, held: u32) -> Vec<Move> {
    let mut q = VecDeque::from([(start, 0)]);
    let mut seen = HashSet::from([start]);
    let mut found = Vec::new();
    while let Some((p, d)) = q.pop_front() {
        let (x, y) = ((p % w) as isize, (p / w) as isize);
        for (nx, ny) in [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)] {
            if nx < 0 || ny < 0 || nx >= w as isize || ny >= h as isize {
                continue;
            }
            let p = ny as usize * w + nx as usize;
            let c = grid[p];
            if c == b'#'
                || c.is_ascii_uppercase() && held & (1 << (c - b'A')) == 0
                || !seen.insert(p)
            {
                continue;
            }
            let key = if c.is_ascii_lowercase() {
                1 << (c - b'a')
            } else {
                0
            };
            if key != 0 && held & key == 0 {
                found.push((p, key, d + 1));
            } else {
                q.push_back((p, d + 1));
            }
        }
    }
    found
}
pub fn answer(text: &str, part2: bool) -> usize {
    let rows: Vec<_> = text
        .trim()
        .lines()
        .map(|r| r.trim_end_matches('\r'))
        .collect();
    let w = rows[0].len();
    let h = rows.len();
    assert!(
        w > 0
            && rows.iter().all(|r| r.len() == w
                && r.bytes()
                    .all(|c| c == b'#' || c == b'.' || c == b'@' || c.is_ascii_alphabetic())),
        "invalid key maze"
    );
    let mut grid = rows.concat().into_bytes();
    let mut starts: Vec<_> = grid
        .iter()
        .enumerate()
        .filter(|(_, c)| **c == b'@')
        .map(|(i, _)| i)
        .collect();
    if part2 && starts.len() == 1 {
        let p = starts[0];
        let (x, y) = (p % w, p / w);
        assert!(
            x > 0 && x < w - 1 && y > 0 && y < h - 1,
            "cannot split entrance"
        );
        for dy in -1..=1 {
            for dx in -1..=1 {
                assert!(b".@".contains(&grid[(p as isize + dy * w as isize + dx) as usize]));
            }
        }
        for q in [p, p - 1, p + 1, p - w, p + w] {
            grid[q] = b'#';
        }
        starts = vec![p - w - 1, p - w + 1, p + w - 1, p + w + 1];
    }
    assert_eq!(
        starts.len(),
        if part2 { 4 } else { 1 },
        "wrong entrance count"
    );
    let mut goal = 0;
    for c in grid.iter().filter(|c| c.is_ascii_lowercase()) {
        let k = 1 << (c - b'a');
        assert_eq!(goal & k, 0, "duplicate key");
        goal |= k;
    }
    let mut positions = [0; 4];
    positions[..starts.len()].copy_from_slice(&starts);
    let start = (positions, 0u32);
    let mut best = HashMap::from([(start, 0)]);
    let mut queue = BinaryHeap::from([Reverse((0, start))]);
    let mut cache: HashMap<(usize, u32), Vec<Move>> = HashMap::new();
    while let Some(Reverse((distance, (positions, held)))) = queue.pop() {
        if best[&(positions, held)] != distance {
            continue;
        }
        if held == goal {
            return distance;
        }
        for robot in 0..starts.len() {
            let moves = cache
                .entry((positions[robot], held))
                .or_insert_with(|| reachable(&grid, w, h, positions[robot], held));
            for &(p, key, steps) in moves.iter() {
                let mut updated = positions;
                updated[robot] = p;
                let next = (updated, held | key);
                let cost = distance + steps;
                if cost < *best.get(&next).unwrap_or(&usize::MAX) {
                    best.insert(next, cost);
                    queue.push(Reverse((cost, next)));
                }
            }
        }
    }
    panic!("unreachable keys")
}
pub fn checks() {
    assert_eq!(answer("#########\n#b.A.@.a#\n#########", false), 8);
    assert_eq!(answer("#######\n#@.a.b#\n#######", false), 4);
    assert_eq!(
        answer(
            "#######\n#a.#Cd#\n##...##\n##.@.##\n##...##\n#cB#Ab#\n#######",
            true
        ),
        8
    );
    assert_eq!(answer("###############\n#d.ABC.#.....a#\n######@#@######\n###############\n######@#@######\n#b.....#.....c#\n###############",true),24);
}
