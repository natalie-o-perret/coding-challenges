use std::collections::VecDeque;
fn distances(rows: &[&[u8]], start: usize) -> Vec<i32> {
    let (h, w) = (rows.len(), rows[0].len());
    let mut d = vec![-1; h * w];
    d[start] = 0;
    let mut q = VecDeque::from([start]);
    while let Some(p) = q.pop_front() {
        for (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)] {
            let x = (p % w) as i32 + dx;
            let y = (p / w) as i32 + dy;
            if x >= 0 && y >= 0 && x < w as i32 && y < h as i32 {
                let v = y as usize * w + x as usize;
                if rows[y as usize][x as usize] != b'#' && d[v] < 0 {
                    d[v] = d[p] + 1;
                    q.push_back(v);
                }
            }
        }
    }
    d
}
pub fn solve(text: &str, radius: i32, saving: i32) -> u64 {
    let rows: Vec<_> = text.lines().map(|l| l.trim_end().as_bytes()).collect();
    assert!(!rows.is_empty());
    let (h, w) = (rows.len(), rows[0].len());
    assert!(rows
        .iter()
        .all(|r| r.len() == w && r.iter().all(|c| b"#.SE".contains(c))));
    let endpoint = |c| {
        let v: Vec<_> = (0..h * w).filter(|&p| rows[p / w][p % w] == c).collect();
        assert_eq!(v.len(), 1);
        v[0]
    };
    let (start, end) = (endpoint(b'S'), endpoint(b'E'));
    let (ds, de) = (distances(&rows, start), distances(&rows, end));
    assert!(ds[end] >= 0);
    let mut count = 0;
    for p in 0..h * w {
        if ds[p] < 0 {
            continue;
        }
        for dx in -radius..=radius {
            for dy in -(radius - dx.abs())..=radius - dx.abs() {
                let (x, y) = ((p % w) as i32 + dx, (p / w) as i32 + dy);
                if dx == 0 && dy == 0 || x < 0 || y < 0 || x >= w as i32 || y >= h as i32 {
                    continue;
                }
                let e = de[y as usize * w + x as usize];
                if e >= 0 && ds[end] - ds[p] - dx.abs() - dy.abs() - e >= saving {
                    count += 1;
                }
            }
        }
    }
    count
}
