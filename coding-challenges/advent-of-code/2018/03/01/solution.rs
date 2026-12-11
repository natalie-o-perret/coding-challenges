use std::collections::{BTreeSet, HashMap, HashSet};

fn natural(source: &str) -> u64 {
    assert!(
        !source.is_empty() && source.bytes().all(|c| c.is_ascii_digit()),
        "invalid claim number"
    );
    source.parse().expect("claim number exceeds u64")
}

fn solve(source: &str) -> u128 {
    let mut claims = Vec::new();
    let mut ids = HashSet::new();
    for line in source.lines().map(str::trim).filter(|l| !l.is_empty()) {
        let (id, rest) = line.strip_prefix('#').unwrap().split_once(" @ ").unwrap();
        let (position, size) = rest.split_once(": ").unwrap();
        let (x, y) = position.split_once(',').unwrap();
        let (w, h) = size.split_once('x').unwrap();
        let id = natural(id);
        let (x, y, w, h) = (natural(x), natural(y), natural(w), natural(h));
        assert!(w > 0 && h > 0 && ids.insert(id), "empty or duplicate claim");
        claims.push((x, y, x.checked_add(w).unwrap(), y.checked_add(h).unwrap()));
    }
    let xs: Vec<_> = claims
        .iter()
        .flat_map(|&(x, _, r, _)| [x, r])
        .collect::<BTreeSet<_>>()
        .into_iter()
        .collect();
    let ys: Vec<_> = claims
        .iter()
        .flat_map(|&(_, y, _, b)| [y, b])
        .collect::<BTreeSet<_>>()
        .into_iter()
        .collect();
    let xi: HashMap<_, _> = xs.iter().enumerate().map(|(i, &v)| (v, i)).collect();
    let yi: HashMap<_, _> = ys.iter().enumerate().map(|(i, &v)| (v, i)).collect();
    let ny = ys.len();
    let mut grid = vec![0i64; xs.len().checked_mul(ny).unwrap()];
    for (x, y, r, b) in claims {
        grid[xi[&x] * ny + yi[&y]] += 1;
        grid[xi[&r] * ny + yi[&y]] -= 1;
        grid[xi[&x] * ny + yi[&b]] -= 1;
        grid[xi[&r] * ny + yi[&b]] += 1;
    }
    let mut area = 0u128;
    for x in 0..xs.len() {
        for y in 0..ny {
            let i = x * ny + y;
            grid[i] = grid[i]
                .checked_add(if x > 0 { grid[i - ny] } else { 0 })
                .unwrap()
                .checked_add(if y > 0 { grid[i - 1] } else { 0 })
                .unwrap()
                .checked_sub(if x > 0 && y > 0 { grid[i - ny - 1] } else { 0 })
                .unwrap();
            if x + 1 < xs.len() && y + 1 < ny && grid[i] > 1 {
                area = area
                    .checked_add(u128::from(xs[x + 1] - xs[x]) * u128::from(ys[y + 1] - ys[y]))
                    .unwrap();
            }
        }
    }
    area
}

fn main() {
    assert_eq!(solve("#1 @ 1,3: 4x4\n#2 @ 3,1: 4x4\n#3 @ 5,5: 2x2"), 4);
    assert_eq!(solve("#1 @ 0,0: 2x2\n#2 @ 2,0: 2x2"), 0);
    assert_eq!(
        solve("#1 @ 0,0: 1000000000x2\n#2 @ 0,0: 1000000000x2"),
        2000000000
    );
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap())
    );
}
