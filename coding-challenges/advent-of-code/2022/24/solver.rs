use std::collections::{HashSet, VecDeque};
fn travel(
    a: (i32, i32),
    b: (i32, i32),
    time: i32,
    w: i32,
    h: i32,
    blocked: &[HashSet<(i32, i32)>],
) -> i32 {
    let period = blocked.len() as i32;
    let mut q = VecDeque::from([(a, time)]);
    let mut seen = HashSet::from([(a, time % period)]);
    while let Some(((x, y), t)) = q.pop_front() {
        if (x, y) == b {
            return t;
        }
        let t = t + 1;
        for p in [(x, y), (x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)] {
            if (p == a || p == b || (0..w).contains(&p.0) && (0..h).contains(&p.1))
                && !blocked[(t % period) as usize].contains(&p)
                && seen.insert((p, t % period))
            {
                q.push_back((p, t));
            }
        }
    }
    panic!("unreachable endpoint")
}
pub fn solve(s: &str, part: u8) -> String {
    let grid: Vec<_> = s.lines().map(str::as_bytes).collect();
    let (h, w) = (grid.len() as i32 - 2, grid[0].len() as i32 - 2);
    assert!(h > 0 && w > 0 && grid.iter().all(|r| r.len() == (w + 2) as usize));
    let start = (
        grid[0].iter().position(|&c| c == b'.').unwrap() as i32 - 1,
        -1,
    );
    let end = (
        grid.last()
            .unwrap()
            .iter()
            .position(|&c| c == b'.')
            .unwrap() as i32
            - 1,
        h,
    );
    let (mut a, mut b) = (h, w);
    while b != 0 {
        (a, b) = (b, a % b);
    }
    let period = h / a * w;
    let mut hazards = Vec::new();
    for y in 0..h {
        for x in 0..w {
            let d = match grid[y as usize + 1][x as usize + 1] {
                b'>' => Some((1, 0)),
                b'<' => Some((-1, 0)),
                b'v' => Some((0, 1)),
                b'^' => Some((0, -1)),
                _ => None,
            };
            if let Some((dx, dy)) = d {
                hazards.push((x, y, dx, dy));
            }
        }
    }
    let blocked: Vec<HashSet<_>> = (0..period)
        .map(|t| {
            hazards
                .iter()
                .map(|&(x, y, dx, dy)| ((x + dx * t).rem_euclid(w), (y + dy * t).rem_euclid(h)))
                .collect()
        })
        .collect();
    let first = travel(start, end, 0, w, h, &blocked);
    if part == 1 {
        first
    } else {
        travel(
            start,
            end,
            travel(end, start, first, w, h, &blocked),
            w,
            h,
            &blocked,
        )
    }
    .to_string()
}
