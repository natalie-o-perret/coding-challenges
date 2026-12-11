use std::collections::HashMap;
pub fn trace(line: &str) -> HashMap<(i64, i64), i64> {
    let mut visited = HashMap::new();
    let (mut x, mut y, mut steps) = (0, 0, 0);
    for token in line.split(',') {
        assert!(token.len() >= 2 && token.is_ascii());
        let count: u64 = token[1..].parse().unwrap();
        let (dx, dy) = match token.as_bytes()[0] {
            b'U' => (0, 1),
            b'D' => (0, -1),
            b'L' => (-1, 0),
            b'R' => (1, 0),
            _ => panic!("invalid direction"),
        };
        for _ in 0..count {
            x += dx;
            y += dy;
            steps += 1;
            if (x, y) != (0, 0) {
                visited.entry((x, y)).or_insert(steps);
            }
        }
    }
    visited
}
pub fn solve(text: &str, part: u8) -> i64 {
    let lines: Vec<_> = text.trim().lines().collect();
    assert_eq!(lines.len(), 2);
    let a = trace(lines[0].trim());
    let b = trace(lines[1].trim());
    a.iter()
        .filter_map(|(&(x, y), &n)| {
            b.get(&(x, y))
                .map(|&m| if part == 1 { x.abs() + y.abs() } else { n + m })
        })
        .min()
        .expect("no intersection")
}
pub fn check() -> bool {
    solve("R8,U5,L5,D3\nU7,R6,D4,L4", 1) == 6
        && solve("R8,U5,L5,D3\nU7,R6,D4,L4", 2) == 30
        && trace("R2,L2,R2")[&(1, 0)] == 1
}
