use std::collections::{HashMap, HashSet};

fn parse(text: &str) -> u32 {
    let rows: Vec<_> = text
        .trim()
        .lines()
        .map(|r| r.trim_end_matches('\r'))
        .collect();
    assert!(
        rows.len() == 5
            && rows
                .iter()
                .all(|r| r.len() == 5 && r.bytes().all(|c| c == b'.' || c == b'#')),
        "invalid bug grid"
    );
    rows.iter()
        .enumerate()
        .flat_map(|(y, r)| {
            r.bytes()
                .enumerate()
                .map(move |(x, c)| if c == b'#' { 1 << (5 * y + x) } else { 0 })
        })
        .sum()
}
fn neighbours(i: i32, recursive: bool) -> Vec<(i32, u32)> {
    let (x, y) = (i % 5, i / 5);
    let mut result = Vec::new();
    for (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)] {
        let (nx, ny) = (x + dx, y + dy);
        if recursive && (nx, ny) == (2, 2) {
            for k in 0..5 {
                result.push((
                    1,
                    if dx == 1 {
                        k * 5
                    } else if dx == -1 {
                        k * 5 + 4
                    } else if dy == 1 {
                        k
                    } else {
                        20 + k
                    },
                ));
            }
        } else if recursive && !(0..5).contains(&nx) || recursive && !(0..5).contains(&ny) {
            result.push((
                -1,
                if nx < 0 {
                    11
                } else if nx > 4 {
                    13
                } else if ny < 0 {
                    7
                } else {
                    17
                },
            ));
        } else if (0..5).contains(&nx) && (0..5).contains(&ny) {
            result.push((0, (ny * 5 + nx) as u32));
        }
    }
    result
}
fn step(levels: &HashMap<i32, u32>, recursive: bool) -> HashMap<i32, u32> {
    let mut result = HashMap::new();
    let extra = i32::from(recursive);
    for l in
        (*levels.keys().min().unwrap_or(&0) - extra)..=(*levels.keys().max().unwrap_or(&0) + extra)
    {
        let mut mask = 0;
        for i in 0..25 {
            if recursive && i == 12 {
                continue;
            }
            let n: u32 = neighbours(i, recursive)
                .into_iter()
                .map(|(d, j)| (levels.get(&(l + d)).unwrap_or(&0) >> j) & 1)
                .sum();
            if n == 1 || n == 2 && levels.get(&l).unwrap_or(&0) & (1 << i) == 0 {
                mask |= 1 << i;
            }
        }
        if mask != 0 {
            result.insert(l, mask);
        }
    }
    result
}
pub fn solve(text: &str, recursive: bool, minutes: usize) -> u32 {
    let mut mask = parse(text);
    if recursive {
        let mut levels = HashMap::from([(0, mask & !(1 << 12))]);
        for _ in 0..minutes {
            levels = step(&levels, true);
        }
        return levels.values().map(|m| m.count_ones()).sum();
    }
    let mut seen = HashSet::new();
    while seen.insert(mask) {
        mask = *step(&HashMap::from([(0, mask)]), false)
            .get(&0)
            .unwrap_or(&0);
    }
    mask
}
pub fn checks() {
    let s = "....#\n#..#.\n#..##\n..#..\n#....";
    assert_eq!(solve(s, false, 200), 2129920);
    assert_eq!(solve(s, true, 10), 99);
    assert_eq!(solve(".....\n.....\n..#..\n.....\n.....", true, 0), 0);
}
pub fn answer(text: &str, part2: bool) -> u32 {
    solve(text, part2, 200)
}
