use std::collections::{HashMap, HashSet};
pub fn solve(s: &str, part: u8) -> String {
    let mut elves = HashSet::new();
    for (y, row) in s.lines().enumerate() {
        for (x, c) in row.bytes().enumerate() {
            assert!(c == b'.' || c == b'#');
            if c == b'#' {
                elves.insert((x as i32, y as i32));
            }
        }
    }
    assert!(!elves.is_empty());
    let dirs = [(0, -1), (0, 1), (-1, 0), (1, 0)];
    for round in 0usize.. {
        let mut proposals = HashMap::new();
        let mut counts = HashMap::<(i32, i32), usize>::new();
        for &(x, y) in &elves {
            if !(-1..=1).any(|dx| {
                (-1..=1).any(|dy| (dx != 0 || dy != 0) && elves.contains(&(x + dx, y + dy)))
            }) {
                continue;
            }
            for i in 0..4 {
                let (dx, dy) = dirs[(round + i) % 4];
                if (-1..=1).all(|z| {
                    !elves.contains(&if dx != 0 {
                        (x + dx, y + z)
                    } else {
                        (x + z, y + dy)
                    })
                }) {
                    let n = (x + dx, y + dy);
                    proposals.insert((x, y), n);
                    *counts.entry(n).or_default() += 1;
                    break;
                }
            }
        }
        let mut moved = false;
        for (old, n) in proposals {
            if counts[&n] == 1 {
                elves.remove(&old);
                elves.insert(n);
                moved = true;
            }
        }
        if part == 2 && !moved {
            return (round + 1).to_string();
        }
        if part == 1 && round == 9 {
            let width = elves.iter().map(|v| v.0).max().unwrap()
                - elves.iter().map(|v| v.0).min().unwrap()
                + 1;
            let height = elves.iter().map(|v| v.1).max().unwrap()
                - elves.iter().map(|v| v.1).min().unwrap()
                + 1;
            return (width * height - elves.len() as i32).to_string();
        }
    }
    unreachable!()
}
