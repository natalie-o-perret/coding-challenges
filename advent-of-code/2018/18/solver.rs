use std::collections::HashMap;
pub fn solve(source: &str, minutes: usize) -> usize {
    let rows: Vec<_> = source.trim().lines().map(str::as_bytes).collect();
    let (w, h) = (rows[0].len(), rows.len());
    assert!(
        w > 0
            && rows
                .iter()
                .all(|r| r.len() == w && r.iter().all(|c| b".|#".contains(c)))
    );
    let mut state: Vec<u8> = rows.concat();
    let mut seen = HashMap::new();
    let mut t = 0;
    while t < minutes {
        if let Some(old) = seen.get(&state) {
            let period = t - old;
            let skip = (minutes - t) / period;
            if skip > 0 {
                t += skip * period;
                continue;
            }
        }
        seen.insert(state.clone(), t);
        let mut next = state.clone();
        for y in 0..h {
            for x in 0..w {
                let (mut trees, mut yards) = (0, 0);
                for ny in y.saturating_sub(1)..(y + 2).min(h) {
                    for nx in x.saturating_sub(1)..(x + 2).min(w) {
                        if nx != x || ny != y {
                            trees += usize::from(state[ny * w + nx] == b'|');
                            yards += usize::from(state[ny * w + nx] == b'#');
                        }
                    }
                }
                let c = state[y * w + x];
                next[y * w + x] = match c {
                    b'.' if trees >= 3 => b'|',
                    b'|' if yards >= 3 => b'#',
                    b'#' if trees == 0 || yards == 0 => b'.',
                    _ => c,
                };
            }
        }
        state = next;
        t += 1;
    }
    state.iter().filter(|&&c| c == b'|').count() * state.iter().filter(|&&c| c == b'#').count()
}
pub fn check() {
    let cycle="#....|..|.|.\n..|.#.#||...\n..#|.|..|#|#\n#..##|||.#|.\n...|#|||#...\n|||#||##|#..\n#....|.||###\n|||||||##.#|\n.#|.|.#.|###\n.|.|.#.|#...\n....|.||..||\n.|##.#||.|||";
    assert_eq!(solve(cycle, 10), 160);
    assert_eq!(solve(cycle, 1000000000), 360);
    assert_eq!(solve(".#.#...|#.\n.....#|##|\n.|..|...#.\n..|#.....#\n#.#|||#|#|\n...#.||...\n.|....|...\n||...#|.#|\n|.||||..|.\n...#.|..|.",10),1147);
    assert_eq!(solve(".|\n#.", 1000000000), 0);
}
