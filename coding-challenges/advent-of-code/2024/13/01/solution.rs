use std::convert::TryInto;
fn gcd(a: i128, b: i128) -> (i128, i128, i128) {
    if b == 0 {
        (a, 1, 0)
    } else {
        let (g, x, y) = gcd(b, a % b);
        (g, y, x - a / b * y)
    }
}
pub fn cost(v: [i128; 6], limit: Option<i128>) -> i128 {
    let [ax, ay, bx, by, px, py] = v;
    let det = ax * by - ay * bx;
    if det != 0 {
        let (na, nb) = (px * by - py * bx, ax * py - ay * px);
        if na % det != 0 || nb % det != 0 {
            return 0;
        }
        let (a, b) = (na / det, nb / det);
        return if a >= 0 && b >= 0 && limit.is_none_or(|m| a <= m && b <= m) {
            3 * a + b
        } else {
            0
        };
    }
    if ax * py != ay * px || bx * py != by * px {
        return 0;
    }
    let (u, v, t) = if ax != 0 || bx != 0 {
        (ax, bx, px)
    } else {
        (ay, by, py)
    };
    if u == 0 && v == 0 {
        return 0;
    }
    if u == 0 {
        return if t % v == 0 && limit.is_none_or(|m| t / v <= m) {
            t / v
        } else {
            0
        };
    }
    if v == 0 {
        return if t % u == 0 && limit.is_none_or(|m| t / u <= m) {
            3 * (t / u)
        } else {
            0
        };
    }
    let (g, x, y) = gcd(u, v);
    if t % g != 0 {
        return 0;
    }
    let (a, b, da, db) = (x * (t / g), y * (t / g), v / g, u / g);
    let (mut lo, mut hi) = (-a.div_euclid(da), b.div_euclid(db));
    if let Some(m) = limit {
        lo = lo.max(-(m - b).div_euclid(db));
        hi = hi.min((m - a).div_euclid(da));
    }
    if lo > hi {
        return 0;
    }
    let k = if 3 * da >= db { lo } else { hi };
    3 * (a + k * da) + b - k * db
}
pub fn solve(source: &str, shifted: bool) -> i128 {
    source
        .replace("\r\n", "\n")
        .trim()
        .split("\n\n")
        .map(|block| {
            let lines: Vec<_> = block.lines().collect();
            assert!(
                lines.len() == 3
                    && lines[0].starts_with("Button A: X+")
                    && lines[1].starts_with("Button B: X+")
                    && lines[2].starts_with("Prize: X=")
            );
            let nums: Vec<i128> = lines
                .iter()
                .enumerate()
                .flat_map(|(i, line)| {
                    let prefix = ["Button A: X+", "Button B: X+", "Prize: X="][i];
                    let separator = if i == 2 { ", Y=" } else { ", Y+" };
                    let (x, y) = line
                        .strip_prefix(prefix)
                        .unwrap()
                        .split_once(separator)
                        .expect("Invalid coordinates");
                    [x, y]
                        .iter()
                        .map(|s| {
                            assert!(!s.is_empty() && s.bytes().all(|c| c.is_ascii_digit()));
                            s.parse::<i128>().unwrap()
                        })
                        .collect::<Vec<_>>()
                })
                .collect();
            let mut v: [i128; 6] = nums.try_into().unwrap();
            if shifted {
                v[4] += 10_000_000_000_000;
                v[5] += 10_000_000_000_000;
            }
            cost(v, if shifted { None } else { Some(100) })
        })
        .sum()
}
fn main() {
    assert_eq!(cost([94, 34, 22, 67, 8400, 5400], Some(100)), 280);
    assert_eq!(cost([2, 2, 1, 1, 4, 4], None), 4);
    assert_eq!(cost([1, 1, 4, 4, 8, 8], None), 2);
    assert_eq!(cost([0, 2, 0, 3, 0, 7], None), 7);
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap(), false)
    );
}
