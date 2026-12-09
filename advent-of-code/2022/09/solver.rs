use std::collections::HashSet;
pub fn solve(s: &str, part: u8) -> String {
    let mut rope = vec![(0i32, 0i32); if part == 1 { 2 } else { 10 }];
    let mut visited = HashSet::from([(0, 0)]);
    for l in s.lines() {
        let (d, n) = l.split_once(' ').unwrap();
        let (dx, dy) = match d {
            "R" => (1, 0),
            "L" => (-1, 0),
            "U" => (0, 1),
            "D" => (0, -1),
            _ => panic!("direction"),
        };
        for _ in 0..n.parse::<usize>().unwrap() {
            rope[0].0 += dx;
            rope[0].1 += dy;
            for i in 1..rope.len() {
                let (a, b) = (rope[i - 1].0 - rope[i].0, rope[i - 1].1 - rope[i].1);
                if a.abs().max(b.abs()) > 1 {
                    rope[i].0 += a.signum();
                    rope[i].1 += b.signum();
                }
            }
            visited.insert(*rope.last().unwrap());
        }
    }
    visited.len().to_string()
}
