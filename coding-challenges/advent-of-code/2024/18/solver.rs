use std::collections::VecDeque;
pub fn distance(points: &[(usize, usize)], n: usize, prefix: usize) -> i32 {
    let mut blocked = vec![false; n * n];
    for &(x, y) in &points[..prefix] {
        blocked[y * n + x] = true;
    }
    if blocked[0] || blocked[n * n - 1] {
        return -1;
    }
    let mut d = vec![-1; n * n];
    d[0] = 0;
    let mut q = VecDeque::from([0]);
    while let Some(p) = q.pop_front() {
        if p == n * n - 1 {
            return d[p];
        }
        for (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)] {
            let x = (p % n) as i32 + dx;
            let y = (p / n) as i32 + dy;
            if x >= 0 && y >= 0 && x < n as i32 && y < n as i32 {
                let v = y as usize * n + x as usize;
                if !blocked[v] && d[v] < 0 {
                    d[v] = d[p] + 1;
                    q.push_back(v);
                }
            }
        }
    }
    -1
}
pub fn solve(text: &str, part: u8, n: usize, prefix: usize) -> String {
    let points: Vec<_> = text
        .lines()
        .map(|l| {
            let (x, y) = l.trim().split_once(',').unwrap();
            let x = x.parse::<usize>().unwrap();
            let y = y.parse::<usize>().unwrap();
            assert!(x < n && y < n);
            (x, y)
        })
        .collect();
    if part == 1 {
        return distance(&points, n, prefix.min(points.len())).to_string();
    }
    assert!(distance(&points, n, points.len()) < 0, "No blocking byte");
    let (mut lo, mut hi) = (0, points.len());
    while hi - lo > 1 {
        let mid = (lo + hi) / 2;
        if distance(&points, n, mid) < 0 {
            hi = mid
        } else {
            lo = mid
        }
    }
    format!("{},{}", points[hi - 1].0, points[hi - 1].1)
}
