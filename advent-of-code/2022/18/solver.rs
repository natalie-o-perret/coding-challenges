use std::collections::{HashSet, VecDeque};
use std::convert::TryInto;
fn neighbours(v: [i32; 3]) -> Vec<[i32; 3]> {
    let mut out = Vec::new();
    for i in 0..3 {
        for d in [-1, 1] {
            let mut n = v;
            n[i] += d;
            out.push(n);
        }
    }
    out
}
pub fn solve(s: &str, part: u8) -> String {
    let cubes: HashSet<[i32; 3]> = s
        .lines()
        .map(|l| {
            let v: Vec<_> = l.split(',').map(|x| x.parse().unwrap()).collect();
            v.try_into().unwrap()
        })
        .collect();
    assert!(!cubes.is_empty());
    if part == 1 {
        return cubes
            .iter()
            .flat_map(|&v| neighbours(v))
            .filter(|n| !cubes.contains(n))
            .count()
            .to_string();
    }
    let mut lo = [0; 3];
    let mut hi = [0; 3];
    for i in 0..3 {
        lo[i] = cubes.iter().map(|v| v[i]).min().unwrap() - 1;
        hi[i] = cubes.iter().map(|v| v[i]).max().unwrap() + 1;
    }
    let mut q = VecDeque::from([lo]);
    let mut seen = HashSet::from([lo]);
    let mut area = 0;
    while let Some(v) = q.pop_front() {
        for n in neighbours(v) {
            if cubes.contains(&n) {
                area += 1;
            } else if (0..3).all(|i| lo[i] <= n[i] && n[i] <= hi[i]) && seen.insert(n) {
                q.push_back(n);
            }
        }
    }
    area.to_string()
}
