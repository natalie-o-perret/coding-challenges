use std::fs;
// shortcut: bot values fit +/-10^30, use wider integers for larger coordinates.
fn solve(source: &str) -> usize {
    let bots: Vec<[i128; 4]> = source
        .lines()
        .filter(|l| !l.trim().is_empty())
        .map(|l| {
            let (p, r) = l
                .trim()
                .strip_prefix("pos=<")
                .unwrap()
                .split_once(">, r=")
                .unwrap();
            let v: Vec<i128> = p.split(',').map(|s| s.parse().unwrap()).collect();
            assert_eq!(v.len(), 3);
            let r: i128 = r.parse().unwrap();
            assert!(r >= 0);
            assert!(
                v.iter()
                    .chain(std::iter::once(&r))
                    .all(|n| *n >= -10_i128.pow(30) && *n <= 10_i128.pow(30)),
                "Bot values must be within +/-10^30"
            );
            [v[0], v[1], v[2], r]
        })
        .collect();
    let best = bots
        .iter()
        .reduce(|a, b| if b[3] > a[3] { b } else { a })
        .expect("No bots");
    bots.iter()
        .filter(|b| (0..3).map(|k| (b[k] - best[k]).abs()).sum::<i128>() <= best[3])
        .count()
}
fn main() {
    assert_eq!(
        solve("pos=<-10,0,0>, r=0\npos=<-10,0,0>, r=0\npos=<1,0,0>, r=0"),
        2
    );
    assert_eq!(solve("pos=<-5,-5,-5>, r=1\npos=<-4,-5,-5>, r=0"), 2);
    assert_eq!(solve("pos=<5,0,0>, r=0\npos=<2,0,0>, r=0"), 1);
    println!(
        "Rust: {}",
        solve(&fs::read_to_string("../input.txt").unwrap())
    );
}
