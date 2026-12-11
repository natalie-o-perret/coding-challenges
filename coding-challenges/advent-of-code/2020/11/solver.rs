use std::collections::{HashMap, HashSet};
pub fn solve(source: &str, part: u8) -> usize {
    let rows: Vec<_> = source.trim().lines().map(str::as_bytes).collect();
    assert!(!rows.is_empty() && !rows[0].is_empty());
    let (h, w) = (rows.len() as i32, rows[0].len() as i32);
    assert!(rows
        .iter()
        .all(|r| r.len() == w as usize && r.iter().all(|c| b".L#".contains(c))));
    let mut seats = HashSet::new();
    let mut occupied = HashSet::new();
    for y in 0..h {
        for x in 0..w {
            if rows[y as usize][x as usize] != b'.' {
                seats.insert((y, x));
            }
            if rows[y as usize][x as usize] == b'#' {
                occupied.insert((y, x));
            }
        }
    }
    let mut neighbours = HashMap::new();
    for &(y, x) in &seats {
        let mut ns = Vec::new();
        for dy in -1..=1 {
            for dx in -1..=1 {
                if dy == 0 && dx == 0 {
                    continue;
                }
                let (mut ny, mut nx) = (y + dy, x + dx);
                while ny >= 0 && ny < h && nx >= 0 && nx < w {
                    if seats.contains(&(ny, nx)) {
                        ns.push((ny, nx));
                        break;
                    }
                    if part == 1 {
                        break;
                    }
                    ny += dy;
                    nx += dx;
                }
            }
        }
        neighbours.insert((y, x), ns);
    }
    loop {
        let next: HashSet<_> = seats
            .iter()
            .copied()
            .filter(|s| {
                let count = neighbours[s]
                    .iter()
                    .filter(|n| occupied.contains(n))
                    .count();
                if occupied.contains(s) {
                    count < if part == 1 { 4 } else { 5 }
                } else {
                    count == 0
                }
            })
            .collect();
        if next == occupied {
            return next.len();
        }
        occupied = next;
    }
}
pub fn check() {
    let s="L.LL.LL.LL\nLLLLLLL.LL\nL.L.L..L..\nLLLL.LL.LL\nL.LL.LL.LL\nL.LLLLL.LL\n..L.L.....\nLLLLLLLLLL\nL.LLLLLL.L\nL.LLLLL.LL";
    assert_eq!(solve(s, 1), 37);
    assert_eq!(solve(s, 2), 26);
    assert_eq!(solve("...", 2), 0);
}
