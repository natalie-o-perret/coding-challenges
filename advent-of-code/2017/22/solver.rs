use std::collections::HashMap;
pub fn infect(source: &str, bursts: usize, evolved: bool) -> usize {
    let rows: Vec<_> = source.lines().collect();
    let n = rows.len();
    assert!(
        n % 2 == 1
            && rows
                .iter()
                .all(|r| r.len() == n && r.bytes().all(|c| c == b'.' || c == b'#'))
    );
    let mut nodes = HashMap::<(i32, i32), u8>::new();
    for (y, row) in rows.iter().enumerate() {
        for (x, c) in row.bytes().enumerate() {
            if c == b'#' {
                nodes.insert((x as i32 - n as i32 / 2, y as i32 - n as i32 / 2), 2);
            }
        }
    }
    let (mut x, mut y, mut direction, mut answer) = (0, 0, 0i32, 0);
    let moves = [(0, -1), (1, 0), (0, 1), (-1, 0)];
    for _ in 0..bursts {
        let state = *nodes.get(&(x, y)).unwrap_or(&0);
        direction = (direction
            + if evolved {
                state as i32 - 1
            } else if state == 2 {
                1
            } else {
                -1
            })
        .rem_euclid(4);
        let next = (state + if evolved { 1 } else { 2 }) % 4;
        if next == 0 {
            nodes.remove(&(x, y));
        } else {
            nodes.insert((x, y), next);
        }
        if next == 2 {
            answer += 1;
        }
        let (dx, dy) = moves[direction as usize];
        x += dx;
        y += dy;
    }
    answer
}
