use std::collections::HashSet;

fn natural(source: &str) -> u64 {
    assert!(
        !source.is_empty() && source.bytes().all(|c| c.is_ascii_digit()),
        "invalid claim number"
    );
    source.parse().expect("claim number exceeds u64")
}

fn solve(source: &str) -> u64 {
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
        claims.push((
            id,
            x,
            y,
            x.checked_add(w).unwrap(),
            y.checked_add(h).unwrap(),
        ));
    }
    let mut overlapping = HashSet::new();
    for (i, &(id, x, y, r, b)) in claims.iter().enumerate() {
        for &(other, ox, oy, oright, obottom) in &claims[..i] {
            if x < oright && ox < r && y < obottom && oy < b {
                overlapping.insert(id);
                overlapping.insert(other);
            }
        }
    }
    let intact: Vec<_> = claims
        .iter()
        .filter(|c| !overlapping.contains(&c.0))
        .collect();
    assert_eq!(intact.len(), 1, "expected exactly one intact claim");
    intact[0].0
}

fn main() {
    assert_eq!(solve("#1 @ 1,3: 4x4\n#2 @ 3,1: 4x4\n#3 @ 5,5: 2x2"), 3);
    assert_eq!(solve("#42 @ 999999999,0: 2x2"), 42);
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap())
    );
}
