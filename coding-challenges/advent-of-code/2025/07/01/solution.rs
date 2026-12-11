use std::{collections::BTreeSet, fs};

fn solve(source: &str) -> usize {
    let text = source.replace("\r\n", "\n");
    let rows: Vec<_> = text
        .trim_end_matches('\n')
        .split('\n')
        .map(str::as_bytes)
        .collect();
    let width = rows[0].len();
    assert!(
        width > 0
            && rows
                .iter()
                .all(|r| r.len() == width && r.iter().all(|c| b".^S".contains(c))),
        "invalid manifold"
    );
    let starts: Vec<_> = rows
        .iter()
        .enumerate()
        .flat_map(|(y, row)| {
            row.iter()
                .enumerate()
                .filter(|(_, c)| **c == b'S')
                .map(move |(x, _)| (y, x))
        })
        .collect();
    assert_eq!(starts.len(), 1, "expected one start");
    let (y, x) = starts[0];
    let (mut beams, mut total) = (BTreeSet::from([x]), 0usize);
    for row in &rows[y + 1..] {
        let mut following = BTreeSet::new();
        for &col in &beams {
            if row[col] == b'^' {
                total = total.checked_add(1).expect("count overflow");
                if col > 0 {
                    following.insert(col - 1);
                }
                if col + 1 < width {
                    following.insert(col + 1);
                }
            } else {
                following.insert(col);
            }
        }
        beams = following;
    }
    total
}

fn main() {
    assert_eq!(solve("..S..\n.....\n..^..\n.^.^.\n..^..\n.....\n"), 4);
    assert_eq!(solve("S\n^\n^\n"), 1);
    println!(
        "Rust: {}",
        solve(&fs::read_to_string("../input.txt").unwrap())
    );
}
