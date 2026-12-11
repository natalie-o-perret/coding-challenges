use std::{collections::HashSet, fs};

fn neighbours((x, y): (i64, i64)) -> [(i64, i64); 8] {
    [
        (x - 1, y - 1),
        (x, y - 1),
        (x + 1, y - 1),
        (x - 1, y),
        (x + 1, y),
        (x - 1, y + 1),
        (x, y + 1),
        (x + 1, y + 1),
    ]
}

fn accessible(rolls: &HashSet<(i64, i64)>, point: (i64, i64)) -> bool {
    neighbours(point)
        .iter()
        .filter(|&&n| rolls.contains(&n))
        .count()
        < 4
}

fn accessible_rolls(source: &str, repeat: bool) -> usize {
    let rows: Vec<_> = source
        .trim_end_matches(['\r', '\n'])
        .split('\n')
        .map(|row| row.trim_end_matches('\r'))
        .collect();
    assert!(
        !rows[0].is_empty()
            && rows
                .iter()
                .all(|row| row.len() == rows[0].len()
                    && row.bytes().all(|c| matches!(c, b'.' | b'@'))),
        "Expected a nonempty rectangular grid of . and @"
    );
    let mut rolls = HashSet::new();
    for (y, row) in rows.iter().enumerate() {
        for (x, cell) in row.bytes().enumerate() {
            if cell == b'@' {
                rolls.insert((x as i64, y as i64));
            }
        }
    }
    let mut pending: Vec<_> = rolls
        .iter()
        .copied()
        .filter(|&point| accessible(&rolls, point))
        .collect();
    if !repeat {
        return pending.len();
    }
    let mut removed = 0;
    while let Some(point) = pending.pop() {
        if !rolls.remove(&point) {
            continue;
        }
        removed += 1;
        for near in neighbours(point).iter().copied() {
            if rolls.contains(&near) && accessible(&rolls, near) {
                pending.push(near);
            }
        }
    }
    removed
}

fn main() {
    assert_eq!(accessible_rolls("@@@\n@@@\n@@@", false), 4);
    assert_eq!(accessible_rolls("@@@\n@@@\n@@@", true), 9);
    assert_eq!(accessible_rolls("@@@@\n@@@@\n@@@@\n@@@@", true), 4);
    assert_eq!(accessible_rolls("@..\n.@.\n..@", true), 3);
    assert_eq!(accessible_rolls(".", true), 0);
    assert_eq!(accessible_rolls("@", false), 1);
    println!(
        "Rust: {}",
        accessible_rolls(&fs::read_to_string("../input.txt").unwrap(), false)
    );
}
