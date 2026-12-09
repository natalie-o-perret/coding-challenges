use std::collections::{HashSet, VecDeque};

#[derive(Clone)]
struct Unit {
    pos: usize,
    kind: u8,
    hp: i32,
}

fn parse(source: &str) -> (usize, Vec<u8>, Vec<Unit>) {
    let rows: Vec<_> = source
        .trim()
        .lines()
        .map(|r| r.trim_end_matches('\r'))
        .collect();
    assert!(rows.len() >= 3 && rows[0].len() >= 3, "Invalid map");
    let w = rows[0].len();
    assert!(
        rows.iter()
            .all(|r| r.len() == w && r.bytes().all(|c| b"#.EG".contains(&c))),
        "Invalid map"
    );
    assert!(
        rows[0]
            .bytes()
            .chain(rows[rows.len() - 1].bytes())
            .all(|c| c == b'#')
            && rows
                .iter()
                .all(|r| r.as_bytes()[0] == b'#' && r.as_bytes()[w - 1] == b'#'),
        "Map must be enclosed"
    );
    let grid = rows.concat().into_bytes();
    let units: Vec<_> = grid
        .iter()
        .enumerate()
        .filter(|(_, c)| **c == b'E' || **c == b'G')
        .map(|(pos, &kind)| Unit { pos, kind, hp: 200 })
        .collect();
    assert!(!units.is_empty(), "No units");
    (w, grid, units)
}

fn neighbours(p: usize, w: usize) -> [usize; 4] {
    [p - w, p - 1, p + 1, p + w]
}

fn battle(source: &str, power: i32, protect: bool) -> Option<i64> {
    let (w, grid, mut units) = parse(source);
    let mut seen = HashSet::new();
    for rounds in 0i64.. {
        let state: Vec<_> = units.iter().map(|u| (u.pos, u.hp)).collect();
        if !seen.insert(state) {
            return None;
        }
        let mut order: Vec<_> = (0..units.len()).collect();
        order.sort_by_key(|&i| units[i].pos);
        for i in order {
            if units[i].hp <= 0 {
                continue;
            }
            let enemies: Vec<_> = (0..units.len())
                .filter(|&j| units[j].hp > 0 && units[j].kind != units[i].kind)
                .collect();
            if enemies.is_empty() {
                return Some(
                    rounds
                        .checked_mul(units.iter().map(|u| i64::from(u.hp.max(0))).sum())
                        .expect("Outcome overflow"),
                );
            }
            if !enemies
                .iter()
                .any(|&j| neighbours(units[i].pos, w).contains(&units[j].pos))
            {
                let occupied: HashSet<_> = units
                    .iter()
                    .enumerate()
                    .filter(|&(j, u)| j != i && u.hp > 0)
                    .map(|(_, u)| u.pos)
                    .collect();
                let targets: HashSet<_> = enemies
                    .iter()
                    .flat_map(|&j| neighbours(units[j].pos, w))
                    .filter(|&p| grid[p] != b'#' && !occupied.contains(&p))
                    .collect();
                let mut dist = vec![usize::MAX; grid.len()];
                let mut first = vec![0; grid.len()];
                let mut queue = VecDeque::from([units[i].pos]);
                dist[units[i].pos] = 0;
                while let Some(p) = queue.pop_front() {
                    for n in neighbours(p, w) {
                        if grid[n] != b'#' && !occupied.contains(&n) && dist[n] == usize::MAX {
                            dist[n] = dist[p] + 1;
                            first[n] = if dist[p] == 0 { n } else { first[p] };
                            queue.push_back(n);
                        }
                    }
                }
                if let Some(target) = targets
                    .into_iter()
                    .filter(|&p| dist[p] != usize::MAX)
                    .min_by_key(|&p| (dist[p], p))
                {
                    units[i].pos = first[target];
                }
            }
            if let Some(j) = enemies
                .into_iter()
                .filter(|&j| neighbours(units[i].pos, w).contains(&units[j].pos))
                .min_by_key(|&j| (units[j].hp, units[j].pos))
            {
                units[j].hp -= if units[i].kind == b'E' { power } else { 3 };
                if protect && units[j].kind == b'E' && units[j].hp <= 0 {
                    return None;
                }
            }
        }
    }
    unreachable!()
}

fn solve(source: &str, part2: bool) -> i64 {
    if !part2 {
        return battle(source, 3, false).expect("Stalemate");
    }
    assert!(parse(source).2.iter().any(|u| u.kind == b'E'), "No elves");
    // Above 200 every elf attack already kills in one hit.
    (3..=200)
        .find_map(|p| battle(source, p, true))
        .expect("No casualty-free elf victory (stalemate or unavoidable death)")
}

fn check() {
    let s = "#######\n#.G...#\n#...EG#\n#.#.#G#\n#..G#E#\n#.....#\n#######";
    assert_eq!(solve(s, false), 27730);
    assert_eq!(solve(s, true), 4988);
    assert_eq!(solve("#####\n#EG.#\n#####", false), 134);
    assert_eq!(solve("#####\n#EG.#\n#####", true), 134);
    assert_eq!(battle("#####\n#E#G#\n#####", 3, false), None);
}
