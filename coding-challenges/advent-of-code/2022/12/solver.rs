use std::collections::{HashMap, HashSet, VecDeque};
pub fn solve(s: &str, part: u8) -> String {
    let mut heights = HashMap::new();
    let (mut start, mut end) = (None, None);
    let rows: Vec<_> = s.lines().collect();
    let w = rows[0].len();
    for (y, row) in rows.iter().enumerate() {
        assert_eq!(row.len(), w);
        for (x, mut c) in row.bytes().enumerate() {
            let p = (x as i32, y as i32);
            if c == b'S' {
                start = Some(p);
                c = b'a';
            }
            if c == b'E' {
                end = Some(p);
                c = b'z';
            }
            assert!(c.is_ascii_lowercase());
            heights.insert(p, c - b'a');
        }
    }
    let (start, end) = (start.unwrap(), end.unwrap());
    let mut q = VecDeque::from([(end, 0)]);
    let mut seen = HashSet::from([end]);
    while let Some((pos, d)) = q.pop_front() {
        if part == 1 && pos == start || part == 2 && heights[&pos] == 0 {
            return d.to_string();
        }
        for (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)] {
            let n = (pos.0 + dx, pos.1 + dy);
            if let Some(&height) = heights.get(&n) {
                if height + 1 >= heights[&pos] && seen.insert(n) {
                    q.push_back((n, d + 1));
                }
            }
        }
    }
    panic!("unreachable end")
}
