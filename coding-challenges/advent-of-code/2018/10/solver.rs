use std::collections::{BTreeSet, HashSet};
use std::convert::TryInto;
pub type Point = [i128; 4];
pub fn parse(text: &str) -> Vec<Point> {
    let points: Vec<Point> = text
        .trim()
        .lines()
        .map(|line| {
            let line = line.trim();
            assert!(
                line.starts_with("position=<") && line.ends_with('>'),
                "Invalid point"
            );
            let (position, velocity) = line[10..line.len() - 1]
                .split_once("> velocity=<")
                .expect("Invalid point");
            let values: Vec<i128> = position
                .split(',')
                .chain(velocity.split(','))
                .map(|v| v.trim().parse().expect("Invalid integer"))
                .collect();
            let p: Point = values.try_into().expect("Four coordinates");
            // shortcut: positions <=10^12 and velocities <=10^6, use big integers for larger skies.
            for (i, &n) in p.iter().enumerate() {
                let limit = if i < 2 { 1_000_000_000_000 } else { 1_000_000 };
                assert!(
                    n >= -limit && n <= limit,
                    "Coordinate bound: position 10^12, velocity 10^6"
                );
            }
            p
        })
        .collect();
    assert!(!points.is_empty());
    points
}
fn bounds(points: &[Point], t: i128) -> (i128, i128, i128, i128) {
    let xs: Vec<_> = points.iter().map(|p| p[0] + p[2] * t).collect();
    let ys: Vec<_> = points.iter().map(|p| p[1] + p[3] * t).collect();
    (
        *xs.iter().min().unwrap(),
        *xs.iter().max().unwrap(),
        *ys.iter().min().unwrap(),
        *ys.iter().max().unwrap(),
    )
}
fn area(points: &[Point], t: i128) -> i128 {
    let (x0, x1, y0, y1) = bounds(points, t);
    (x1 - x0 + 1)
        .checked_mul(y1 - y0 + 1)
        .expect("Area overflow")
}
pub fn alignment(points: &[Point]) -> i128 {
    let mut cuts = BTreeSet::from([0]);
    for p in points {
        for q in points {
            for axis in 0..2 {
                let dv = p[axis + 2] - q[axis + 2];
                if dv != 0 {
                    let t = ((q[axis] - p[axis]) * dv.signum()).div_euclid(dv.abs());
                    if t >= 0 {
                        cuts.insert(t);
                        cuts.insert(t + 1);
                    }
                }
            }
        }
    }
    let sorted: Vec<_> = cuts.iter().copied().collect();
    let mut candidates = cuts;
    for pair in sorted.windows(2) {
        let (lo, hi) = (pair[0], pair[1]);
        if hi - lo > 2 {
            let (a0, a1, a2) = (area(points, lo), area(points, lo + 1), area(points, lo + 2));
            let a = (a2 - 2 * a1 + a0) / 2;
            let b = a1 - a0 - a;
            if a > 0 {
                let v = (-b).div_euclid(2 * a);
                for d in [v, v + 1] {
                    candidates.insert((lo + d).clamp(lo, hi));
                }
            }
        }
    }
    *candidates
        .iter()
        .min_by_key(|&&t| (area(points, t), t))
        .unwrap()
}
pub fn render(points: &[Point], t: i128) -> String {
    let (x0, x1, y0, y1) = bounds(points, t);
    let occupied: HashSet<_> = points
        .iter()
        .map(|p| (p[0] + p[2] * t, p[1] + p[3] * t))
        .collect();
    (y0..=y1)
        .map(|y| {
            (x0..=x1)
                .map(|x| if occupied.contains(&(x, y)) { '#' } else { '.' })
                .collect::<String>()
        })
        .collect::<Vec<_>>()
        .join("\n")
}
pub fn checks() {
    let p = [[0, 0, 1, 0], [2_000_000_000, 0, -1, 0]];
    assert_eq!(alignment(&p), 1_000_000_000);
    assert_eq!(render(&p, 1_000_000_000), "#");
    assert_eq!(alignment(&[[0, 0, 0, 0], [2, 2, 0, 0]]), 0);
    assert_eq!(alignment(&[[0, 0, 0, 0], [4, 40, -1, -2]]), 20);
}
