use std::collections::HashSet;
fn fill(
    x: i32,
    y: i32,
    max: i32,
    clay: &HashSet<(i32, i32)>,
    flow: &mut HashSet<(i32, i32)>,
    settled: &mut HashSet<(i32, i32)>,
) -> bool {
    if y > max {
        return false;
    }
    if clay.contains(&(x, y)) || settled.contains(&(x, y)) {
        return true;
    }
    flow.insert((x, y));
    if !fill(x, y + 1, max, clay, flow, settled) {
        return false;
    }
    let mut ends = Vec::new();
    for direction in [-1, 1] {
        let mut n = x;
        loop {
            if clay.contains(&(n + direction, y)) {
                ends.push((n, true));
                break;
            }
            n += direction;
            flow.insert((n, y));
            if !fill(n, y + 1, max, clay, flow, settled) {
                ends.push((n, false));
                break;
            }
        }
    }
    if ends[0].1 && ends[1].1 {
        for n in ends[0].0..=ends[1].0 {
            settled.insert((n, y));
        }
        true
    } else {
        false
    }
}
pub fn solve(source: &str) -> (usize, usize) {
    let mut clay = HashSet::new();
    for line in source.trim().lines() {
        let parts: Vec<_> = line.split(", ").collect();
        assert_eq!(parts.len(), 2);
        let a: Vec<_> = parts[0].split('=').collect();
        let b: Vec<_> = parts[1].split('=').collect();
        assert!(
            a.len() == 2
                && b.len() == 2
                && ((a[0] == "x" && b[0] == "y") || (a[0] == "y" && b[0] == "x"))
        );
        let f: i32 = a[1].parse().unwrap();
        let range: Vec<i32> = b[1].split("..").map(|v| v.parse().unwrap()).collect();
        assert!(range.len() == 2 && f >= 0 && range[0] >= 0 && range[0] <= range[1]);
        for n in range[0]..=range[1] {
            clay.insert(if a[0] == "x" { (f, n) } else { (n, f) });
        }
    }
    let ymin = clay.iter().map(|p| p.1).min().unwrap();
    let ymax = clay.iter().map(|p| p.1).max().unwrap();
    let mut flow = HashSet::new();
    let mut settled = HashSet::new();
    fill(500, 0, ymax, &clay, &mut flow, &mut settled);
    (
        flow.iter().filter(|p| p.1 >= ymin && p.1 <= ymax).count(),
        settled
            .iter()
            .filter(|p| p.1 >= ymin && p.1 <= ymax)
            .count(),
    )
}
pub fn check() {
    assert_eq!(
        solve("x=498, y=1..2\nx=501, y=1..3\ny=3, x=500..501"),
        (4, 0)
    );
    assert_eq!(solve("x=495, y=2..7\ny=7, x=495..501\nx=501, y=3..7\nx=498, y=2..4\nx=506, y=1..2\nx=498, y=10..13\nx=504, y=10..13\ny=13, x=498..504"),(57,29));
    assert_eq!(solve("y=2, x=499..501"), (2, 0));
    assert_eq!(
        solve("x=499, y=1..3\nx=501, y=1..3\ny=3, x=499..501"),
        (8, 2)
    );
}
