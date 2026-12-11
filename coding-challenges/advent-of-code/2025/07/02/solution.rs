use std::fs;

fn solve(source: &str) -> u128 {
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
    let mut beams = vec![0u128; width];
    beams[x] = 1;
    let mut escaped = 0u128;
    for row in &rows[y + 1..] {
        let mut following = vec![0u128; width];
        for (col, &count) in beams.iter().enumerate() {
            if row[col] == b'^' {
                if col > 0 {
                    following[col - 1] = following[col - 1]
                        .checked_add(count)
                        .expect("timelines exceed u128");
                } else {
                    escaped = escaped.checked_add(count).expect("timelines exceed u128");
                }
                if col + 1 < width {
                    following[col + 1] = following[col + 1]
                        .checked_add(count)
                        .expect("timelines exceed u128");
                } else {
                    escaped = escaped.checked_add(count).expect("timelines exceed u128");
                }
            } else {
                following[col] = following[col]
                    .checked_add(count)
                    .expect("timelines exceed u128");
            }
        }
        beams = following;
    }
    beams.iter().fold(escaped, |a, b| {
        a.checked_add(*b).expect("timelines exceed u128")
    })
}

fn main() {
    assert_eq!(solve("..S..\n.....\n..^..\n.^.^.\n..^..\n.....\n"), 6);
    assert_eq!(solve("S\n^\n^\n"), 2);
    assert_eq!(solve("S.\n^.\n"), 2);
    println!(
        "Rust: {}",
        solve(&fs::read_to_string("../input.txt").unwrap())
    );
}
