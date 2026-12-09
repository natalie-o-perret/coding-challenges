use std::collections::{HashMap, HashSet, VecDeque};
type Point = (i64, i64);
fn direction(a: Point, b: Point) -> Point {
    let (dx, dy) = (b.0 - a.0, b.1 - a.1);
    let (mut x, mut y) = (dx.abs(), dy.abs());
    while y != 0 {
        (x, y) = (y, x % y);
    }
    (dx / x, dy / x)
}
fn visible(points: &[Point], a: Point) -> usize {
    points
        .iter()
        .filter(|&&b| b != a)
        .map(|&b| direction(a, b))
        .collect::<HashSet<_>>()
        .len()
}
pub fn vaporize(points: &[Point], base: Point, target: usize) -> i64 {
    let mut groups: HashMap<Point, Vec<Point>> = HashMap::new();
    for &p in points {
        if p != base {
            groups.entry(direction(base, p)).or_default().push(p);
        }
    }
    let mut rays: HashMap<_, VecDeque<_>> = groups
        .into_iter()
        .map(|(d, mut ps)| {
            ps.sort_by_key(|p| (p.0 - base.0).pow(2) + (p.1 - base.1).pow(2));
            (d, ps.into())
        })
        .collect();
    let mut dirs: Vec<_> = rays.keys().copied().collect();
    let half = |d: Point| if d.0 > 0 || d.0 == 0 && d.1 < 0 { 0 } else { 1 };
    dirs.sort_by(|&a, &b| {
        half(a)
            .cmp(&half(b))
            .then_with(|| (b.0 * a.1 - b.1 * a.0).cmp(&0))
    });
    let mut count = 0;
    while rays.values().any(|q| !q.is_empty()) {
        for d in &dirs {
            if let Some(p) = rays.get_mut(d).unwrap().pop_front() {
                count += 1;
                if count == target {
                    return 100 * p.0 + p.1;
                }
            }
        }
    }
    panic!("not enough asteroids")
}
pub fn solve(text: &str, part: u8) -> i64 {
    let rows: Vec<_> = text.trim().lines().map(str::trim).collect();
    assert!(!rows.is_empty() && !rows[0].is_empty());
    let mut points = Vec::new();
    for (y, r) in rows.iter().enumerate() {
        assert!(r.len() == rows[0].len());
        for (x, c) in r.bytes().enumerate() {
            assert!(c == b'.' || c == b'#');
            if c == b'#' {
                points.push((x as i64, y as i64));
            }
        }
    }
    let base = points
        .iter()
        .copied()
        .reduce(|a, b| {
            if visible(&points, b) > visible(&points, a) {
                b
            } else {
                a
            }
        })
        .expect("no asteroids");
    if part == 1 {
        visible(&points, base) as i64
    } else {
        vaporize(&points, base, 200)
    }
}
pub fn check() -> bool {
    solve(".#..#\n.....\n#####\n....#\n...##", 1) == 8
        && vaporize(&[(1, 1), (1, 0), (2, 1), (1, 2), (0, 1), (1, 3)], (1, 1), 5) == 103
        && vaporize(
            &[(0, 0), (2000000000, -1999999999), (1999999999, -1999999998)],
            (0, 0),
            1,
        ) == 198000000001
}
