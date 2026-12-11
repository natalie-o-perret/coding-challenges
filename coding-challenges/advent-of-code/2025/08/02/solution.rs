use std::{convert::TryInto, fs};

fn root(parent: &mut [usize], mut i: usize) -> usize {
    while parent[i] != i {
        parent[i] = parent[parent[i]];
        i = parent[i];
    }
    i
}

fn solve(source: &str) -> i64 {
    let points: Vec<[i64; 3]> = source
        .lines()
        .map(|line| {
            let fields: Vec<_> = line.split(',').collect();
            assert_eq!(fields.len(), 3, "expected three coordinates");
            let coordinates: Vec<i64> = fields
                .iter()
                .map(|s| {
                    let digits = s.strip_prefix('-').unwrap_or(s);
                    assert!(
                        !digits.is_empty() && digits.bytes().all(|c| c.is_ascii_digit()),
                        "invalid coordinate"
                    );
                    let x: i64 = s.parse().unwrap();
                    assert!(
                        (-1_000_000_000..=1_000_000_000).contains(&x),
                        "coordinate exceeds 10^9"
                    );
                    x
                })
                .collect();
            coordinates.try_into().unwrap()
        })
        .collect();
    let n = points.len();
    // shortcut: quadratic edge storage, replace all-pairs sorting above 3000 boxes
    assert!((2..=3000).contains(&n), "expected 2..3000 boxes");
    let mut edges = Vec::new();
    for i in 0..n {
        for j in i + 1..n {
            let distance: i128 = (0..3)
                .map(|k| (points[i][k] as i128 - points[j][k] as i128).pow(2))
                .sum();
            edges.push((distance, i, j));
        }
    }
    edges.sort_unstable();
    let mut parent: Vec<_> = (0..n).collect();
    let mut sizes = vec![1usize; n];
    let mut remaining = n;
    for (_, i, j) in edges {
        let (mut a, mut b) = (root(&mut parent, i), root(&mut parent, j));
        if a != b {
            if sizes[a] < sizes[b] {
                std::mem::swap(&mut a, &mut b);
            }
            parent[b] = a;
            sizes[a] += sizes[b];
            remaining -= 1;
            if remaining == 1 {
                return points[i][0] * points[j][0];
            }
        }
    }
    unreachable!("complete graph must connect")
}

fn main() {
    assert_eq!(solve("1,0,0\n4,100,100\n8,0,0\n12,100,100\n"), 4);
    assert_eq!(solve("1,0,0\n2,0,0\n4,0,0\n8,0,0\n"), 32);
    assert_eq!(solve("1,0,0\n3,0,0\n5,0,0\n7,0,0\n"), 35);
    assert_eq!(
        solve("-1000000000,0,0\n1000000000,0,0\n"),
        -1_000_000_000_000_000_000
    );
    println!(
        "Rust: {}",
        solve(&fs::read_to_string("../input.txt").unwrap())
    );
}
