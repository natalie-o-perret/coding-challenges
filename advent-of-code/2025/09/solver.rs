use std::collections::{HashMap, HashSet};

const SAMPLE: &str = "7,1\n11,1\n11,7\n9,7\n9,5\n2,5\n2,3\n7,3";
const NOTCH: &str = "0,0\n4,0\n4,4\n3,4\n3,1\n1,1\n1,4\n0,4";
const THIN: &str = "0,0\n3,0\n3,3\n2,3\n2,1\n1,1\n1,3\n0,3";
const NECK: &str = "0,0\n10,0\n10,10\n8,10\n8,6\n6,6\n6,4\n8,4\n8,2\n2,2\n2,4\n5,4\n5,10\n0,10";

fn axis(values: impl Iterator<Item = i64>) -> Vec<i64> {
    let mut sorted: Vec<_> = values.collect();
    sorted.sort_unstable();
    sorted.dedup();
    let mut result = vec![sorted[0] - 1];
    for &v in &sorted {
        if v > result.last().unwrap() + 1 {
            result.push(result.last().unwrap() + 1);
        }
        result.push(v);
    }
    result.push(sorted.last().unwrap() + 1);
    result
}

pub fn solve(source: &str, filled: bool) -> i64 {
    let points: Vec<(i64, i64)> = source
        .trim()
        .lines()
        .map(|line| {
            let pair: Vec<_> = line
                .split(',')
                .map(|s| {
                    assert!(
                        !s.is_empty() && s.bytes().all(|c| c.is_ascii_digit()),
                        "expected x,y"
                    );
                    let v: i64 = s.parse().expect("coordinate overflow");
                    assert!(v <= 1_000_000_000, "coordinate bound");
                    v
                })
                .collect();
            assert_eq!(pair.len(), 2, "expected x,y");
            (pair[0], pair[1])
        })
        .collect();
    let n = points.len();
    assert!((2..=2000).contains(&n), "red tile count");
    assert_eq!(
        points.iter().collect::<HashSet<_>>().len(),
        n,
        "duplicate tile"
    );
    let mut compressed = None;
    if filled {
        assert!(n >= 4, "expected polygon");
        for i in 0..n {
            let (x, y) = points[i];
            let (xx, yy) = points[(i + 1) % n];
            assert!(x == xx || y == yy, "nonorthogonal edge");
            for j in 0..i {
                let (a, b) = points[j];
                let (aa, bb) = points[(j + 1) % n];
                let l = x.min(xx).max(a.min(aa));
                let r = x.max(xx).min(a.max(aa));
                let t = y.min(yy).max(b.min(bb));
                let bottom = y.max(yy).min(b.max(bb));
                let adjacent = i == j + 1 || (j == 0 && i == n - 1);
                assert!(
                    l > r || t > bottom || (adjacent && l == r && t == bottom),
                    "self intersection"
                );
            }
        }
        let xs = axis(points.iter().map(|p| p.0));
        let ys = axis(points.iter().map(|p| p.1));
        let (w, h) = (xs.len(), ys.len());
        assert!(w * h <= 4_000_000, "compressed grid bound");
        let xi: HashMap<_, _> = xs.iter().enumerate().map(|(i, &v)| (v, i)).collect();
        let yi: HashMap<_, _> = ys.iter().enumerate().map(|(i, &v)| (v, i)).collect();
        let mut grid = vec![0u8; w * h];
        for i in 0..n {
            let (x, y) = points[i];
            let (xx, yy) = points[(i + 1) % n];
            for row in yi[&y].min(yi[&yy])..=yi[&y].max(yi[&yy]) {
                for col in xi[&x].min(xi[&xx])..=xi[&x].max(xi[&xx]) {
                    grid[row * w + col] = 1;
                }
            }
        }
        let mut crossings = Vec::new();
        for row in 0..h {
            crossings.clear();
            for i in 0..n {
                let (x, y) = points[i];
                let (xx, yy) = points[(i + 1) % n];
                if x == xx && yi[&y].min(yi[&yy]) <= row && row < yi[&y].max(yi[&yy]) {
                    crossings.push(xi[&x]);
                }
            }
            crossings.sort_unstable();
            assert_eq!(crossings.len() % 2, 0, "odd scanline crossings");
            for span in crossings.chunks_exact(2) {
                for col in span[0]..=span[1] {
                    grid[row * w + col] = 1;
                }
            }
        }
        let stride = w + 1;
        let mut prefix = vec![0i64; (h + 1) * stride];
        for y in 0..h {
            for x in 0..w {
                prefix[(y + 1) * stride + x + 1] = i64::from(grid[y * w + x] == 0)
                    + prefix[y * stride + x + 1]
                    + prefix[(y + 1) * stride + x]
                    - prefix[y * stride + x];
            }
        }
        compressed = Some((xi, yi, prefix, stride));
    }
    let mut best = 0;
    for i in 0..n {
        for j in 0..i {
            let (x, y) = points[i];
            let (xx, yy) = points[j];
            let area = ((x - xx).abs() + 1) * ((y - yy).abs() + 1);
            if area <= best {
                continue;
            }
            if let Some((xi, yi, p, s)) = &compressed {
                let (l, r) = (xi[&x].min(xi[&xx]), xi[&x].max(xi[&xx]));
                let (t, b) = (yi[&y].min(yi[&yy]), yi[&y].max(yi[&yy]));
                if p[(b + 1) * s + r + 1] - p[t * s + r + 1] - p[(b + 1) * s + l] + p[t * s + l]
                    != 0
                {
                    continue;
                }
            }
            best = area;
        }
    }
    best
}

pub fn self_test() {
    assert_eq!((solve(SAMPLE, false), solve(SAMPLE, true)), (50, 24));
    assert_eq!((solve(NOTCH, false), solve(NOTCH, true)), (25, 10));
    assert_eq!(solve(THIN, true), 16);
    assert_eq!((solve(NECK, false), solve(NECK, true)), (121, 42));
    assert_eq!(
        solve(
            "0,0\n1000000000,0\n1000000000,1000000000\n0,1000000000",
            true
        ),
        1000000002000000001
    );
}
