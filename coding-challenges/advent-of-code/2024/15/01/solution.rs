use std::collections::HashSet;
pub fn solve(source: &str, wide: bool) -> i64 {
    let source = source.replace("\r\n", "\n");
    let (grid, moves) = source
        .trim()
        .split_once("\n\n")
        .expect("Expected warehouse and moves");
    let rows: Vec<_> = grid.lines().collect();
    assert!(!rows.is_empty() && !rows[0].is_empty());
    let width = rows[0].len();
    let (mut walls, mut boxes) = (HashSet::new(), HashSet::new());
    let mut players = Vec::new();
    let scale = if wide { 2 } else { 1 };
    for (y, row) in rows.iter().enumerate() {
        assert_eq!(row.len(), width);
        for (x, c) in row.bytes().enumerate() {
            assert!(b"#.@O".contains(&c));
            if x == 0 || x + 1 == width || y == 0 || y + 1 == rows.len() {
                assert_eq!(c, b'#');
            }
            let p = (x as i32 * scale, y as i32);
            match c {
                b'#' => {
                    for i in 0..scale {
                        walls.insert((p.0 + i, p.1));
                    }
                }
                b'O' => {
                    boxes.insert(p);
                }
                b'@' => players.push(p),
                _ => {}
            }
        }
    }
    assert_eq!(players.len(), 1);
    let mut player = players[0];
    for c in moves.chars().filter(|c| !c.is_whitespace()) {
        let (dx, dy) = match c {
            '<' => (-1, 0),
            '>' => (1, 0),
            '^' => (0, -1),
            'v' => (0, 1),
            _ => panic!("Invalid move"),
        };
        let target = (player.0 + dx, player.1 + dy);
        let mut todo = vec![target];
        let mut moving = HashSet::new();
        let mut blocked = false;
        while let Some(p) = todo.pop() {
            if walls.contains(&p) {
                blocked = true;
                break;
            }
            let b = if boxes.contains(&p) {
                Some(p)
            } else if wide && boxes.contains(&(p.0 - 1, p.1)) {
                Some((p.0 - 1, p.1))
            } else {
                None
            };
            if let Some(b) = b {
                if moving.insert(b) {
                    for i in 0..scale {
                        let d = (b.0 + i + dx, b.1 + dy);
                        if !(d.1 == b.1 && d.0 >= b.0 && d.0 < b.0 + scale) {
                            todo.push(d);
                        }
                    }
                }
            }
        }
        if !blocked {
            for p in &moving {
                boxes.remove(p);
            }
            for p in moving {
                boxes.insert((p.0 + dx, p.1 + dy));
            }
            player = target;
        }
    }
    boxes.iter().map(|&(x, y)| 100 * y as i64 + x as i64).sum()
}
fn main() {
    assert_eq!(solve("#####\n#@O.#\n#####\n\n>", false), 103);
    assert_eq!(solve("#####\n#@O.#\n#####\n\n>>", true), 105);
    assert_eq!(solve("#####\n#.#.#\n#.O.#\n#.@.#\n#####\n\n^", true), 204);
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap(), false)
    );
}
