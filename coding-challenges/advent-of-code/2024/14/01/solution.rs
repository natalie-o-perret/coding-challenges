use std::convert::TryInto;
pub fn solve(source: &str, tree: bool, w: i64, h: i64) -> i64 {
    let robots: Vec<[i64; 4]> = source
        .lines()
        .map(|line| {
            let parts: Vec<_> = line.split_whitespace().collect();
            assert!(parts.len() == 2 && parts[0].starts_with("p=") && parts[1].starts_with("v="));
            parts
                .iter()
                .flat_map(|s| s[2..].split(',').map(|s| s.parse().unwrap()))
                .collect::<Vec<_>>()
                .try_into()
                .unwrap()
        })
        .collect();
    assert!(!robots.is_empty());
    let position = |r: [i64; 4], t: i64| {
        (
            (r[0].rem_euclid(w) + t * r[2].rem_euclid(w)).rem_euclid(w),
            (r[1].rem_euclid(h) + t * r[3].rem_euclid(h)).rem_euclid(h),
        )
    };
    if tree {
        // A connected picture maximises adjacency even with background robots near the edges.
        let mut a = w;
        let mut b = h;
        while b != 0 {
            let r = a % b;
            a = b;
            b = r;
        }
        let mut best = 0;
        let mut best_score = (i64::MIN, 0);
        for t in 0..w / a * h {
            let points: std::collections::HashSet<_> =
                robots.iter().map(|&r| position(r, t)).collect();
            let adjacent: i64 = points
                .iter()
                .map(|&(x, y)| {
                    [(x + 1, y), (x, y + 1)]
                        .iter()
                        .filter(|q| points.contains(q))
                        .count() as i64
                })
                .sum();
            let score = (
                adjacent - 4 * (robots.len() - points.len()) as i64,
                points.len(),
            );
            if score > best_score {
                best = t;
                best_score = score;
            }
        }
        return best;
    }
    let mut q = [0; 4];
    for r in robots {
        let (x, y) = position(r, 100);
        if x != w / 2 && y != h / 2 {
            q[(x > w / 2) as usize + 2 * (y > h / 2) as usize] += 1;
        }
    }
    q.iter().product()
}
fn main() {
    assert_eq!(solve("p=0,0 v=1,0\np=15,0 v=-1,0", true, 101, 103), 7);
    assert_eq!(solve("p=0,0 v=0,0", false, 101, 103), 0);
    println!(
        "Rust: {}",
        solve(
            &std::fs::read_to_string("../input.txt").unwrap(),
            false,
            101,
            103
        )
    );
}
