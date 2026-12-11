use std::fs;
fn root(parent: &mut [usize], mut i: usize) -> usize {
    while parent[i] != i {
        parent[i] = parent[parent[i]];
        i = parent[i];
    }
    i
}
// shortcut: coordinates fit +/-10^30, use wider integers for larger inputs.
fn solve(source: &str) -> usize {
    let points: Vec<Vec<i128>> = source
        .lines()
        .filter(|l| !l.trim().is_empty())
        .map(|l| {
            let p: Vec<i128> = l.split(',').map(|s| s.trim().parse().unwrap()).collect();
            assert_eq!(p.len(), 4);
            assert!(
                p.iter()
                    .all(|n| *n >= -10_i128.pow(30) && *n <= 10_i128.pow(30)),
                "Coordinates must be within +/-10^30"
            );
            p
        })
        .collect();
    let mut parent: Vec<usize> = (0..points.len()).collect();
    for i in 0..points.len() {
        for j in 0..i {
            if points[i]
                .iter()
                .zip(&points[j])
                .map(|(a, b)| (a - b).abs())
                .sum::<i128>()
                <= 3
            {
                let a = root(&mut parent, i);
                let b = root(&mut parent, j);
                parent[a] = b;
            }
        }
    }
    (0..points.len())
        .filter(|&i| root(&mut parent, i) == i)
        .count()
}
fn main() {
    assert_eq!(solve("0,0,0,0\n0,0,0,0\n3,0,0,0\n6,0,0,0\n10,0,0,0"), 2);
    assert_eq!(solve(""), 0);
    println!(
        "Rust: {}",
        solve(&fs::read_to_string("../input.txt").unwrap())
    );
}
