fn solve(s: &str, part: u8) -> String {
    let (mut x, mut y, mut d) = (0i64, 0i64, 0usize);
    let mut first = None;
    let mut seen = std::collections::HashSet::from([(0, 0)]);
    for raw in s.trim().split(',') {
        let t = raw.trim();
        assert!(t.len() > 1);
        d = match t.as_bytes()[0] {
            b'R' => (d + 1) % 4,
            b'L' => (d + 3) % 4,
            _ => panic!("invalid turn"),
        };
        let n: u64 = t[1..].parse().unwrap();
        let (dx, dy) = [(0, 1), (1, 0), (0, -1), (-1, 0)][d];
        for _ in 0..n {
            x += dx;
            y += dy;
            if !seen.insert((x, y)) && first.is_none() {
                first = Some(x.abs() + y.abs());
            }
        }
    }
    (if part == 1 {
        x.abs() + y.abs()
    } else {
        first.expect("no repeated location")
    })
    .to_string()
}
fn main() {
    assert_eq!(solve("R8, R4, R4, R8", 1), ["8", "4"][1 as usize - 1]);
    let input = std::fs::read_to_string("../input.txt").unwrap();
    println!("Rust: {}", solve(&input, 1));
}
