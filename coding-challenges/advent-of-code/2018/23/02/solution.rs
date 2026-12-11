use std::{cmp::Reverse, collections::BinaryHeap, fs};
fn distance(p: [i128; 3], c: [i128; 3], size: i128) -> i128 {
    (0..3)
        .map(|k| (c[k] - p[k]).max(0).max(p[k] - (c[k] + size - 1)))
        .sum()
}
fn cube(bots: &[[i128; 4]], c: [i128; 3], size: i128) -> (Reverse<usize>, i128, i128, [i128; 3]) {
    let count = bots
        .iter()
        .filter(|b| distance([b[0], b[1], b[2]], c, size) <= b[3])
        .count();
    (Reverse(count), distance([0; 3], c, size), size, c)
}
// shortcut: bot values fit +/-10^30, use wider integers for larger coordinates.
fn solve(source: &str) -> i128 {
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
    assert!(!bots.is_empty());
    let low = std::array::from_fn(|k| bots.iter().map(|b| b[k] - b[3]).min().unwrap());
    let span = (0..3)
        .map(|k| bots.iter().map(|b| b[k] + b[3]).max().unwrap() - low[k])
        .max()
        .unwrap();
    let mut size = 1;
    while size <= span {
        size *= 2;
    }
    let mut queue = BinaryHeap::from([Reverse(cube(&bots, low, size))]);
    while let Some(Reverse((_, d, size, c))) = queue.pop() {
        if size == 1 {
            return d;
        }
        let half = size / 2;
        for x in [0, half] {
            for y in [0, half] {
                for z in [0, half] {
                    queue.push(Reverse(cube(&bots, [c[0] + x, c[1] + y, c[2] + z], half)));
                }
            }
        }
    }
    unreachable!()
}
fn main() {
    assert_eq!(
        solve("pos=<-10,0,0>, r=0\npos=<-10,0,0>, r=0\npos=<1,0,0>, r=0"),
        10
    );
    assert_eq!(solve("pos=<5,0,0>, r=0\npos=<2,0,0>, r=0"), 2);
    assert_eq!(solve("pos=<-5,-5,-5>, r=1\npos=<-4,-5,-5>, r=0"), 14);
    println!(
        "Rust: {}",
        solve(&fs::read_to_string("../input.txt").unwrap())
    );
}
