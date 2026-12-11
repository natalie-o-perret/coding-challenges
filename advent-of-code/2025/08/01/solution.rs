use std::{convert::TryInto, fs};

fn root(parent: &mut [usize], mut i: usize) -> usize {
    while parent[i] != i {
        parent[i] = parent[parent[i]];
        i = parent[i];
    }
    i
}

fn solve(source: &str, count: usize) -> u64 {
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
    assert!(count <= edges.len(), "not enough pairs");
    let mut parent: Vec<_> = (0..n).collect();
    let mut sizes = vec![1u64; n];
    for &(_, i, j) in edges.iter().take(count) {
        let (mut a, mut b) = (root(&mut parent, i), root(&mut parent, j));
        if a != b {
            if sizes[a] < sizes[b] {
                std::mem::swap(&mut a, &mut b);
            }
            parent[b] = a;
            sizes[a] += sizes[b];
        }
    }
    let mut circuits: Vec<_> = (0..n)
        .filter(|&i| parent[i] == i)
        .map(|i| sizes[i])
        .collect();
    circuits.sort_unstable_by(|a, b| b.cmp(a));
    circuits.iter().take(3).product()
}

fn main() {
    assert_eq!(solve("1,0,0\n4,100,100\n8,0,0\n12,100,100\n", 2), 4);
    assert_eq!(
        solve("-999999998,0,0\n1,0,0\n1000000000,0,0\n1,1,0\n", 3),
        4
    );
    assert_eq!(solve("1,0,0\n2,0,0\n4,0,0\n8,0,0\n", 3), 3);
    assert_eq!(solve("1,0,0\n3,0,0\n5,0,0\n7,0,0\n", 2), 3);
    println!(
        "Rust: {}",
        solve(&fs::read_to_string("../input.txt").unwrap(), 1000)
    );
}
