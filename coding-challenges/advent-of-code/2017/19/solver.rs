use std::collections::HashSet;
pub fn trace(source: &str) -> (String, usize) {
    let grid: Vec<&[u8]> = source.lines().map(str::as_bytes).collect();
    assert!(!grid.is_empty());
    let entrances: Vec<_> = grid[0]
        .iter()
        .enumerate()
        .filter(|(_, c)| **c == b'|')
        .map(|(i, _)| i)
        .collect();
    assert_eq!(entrances.len(), 1);
    let at = |x: i64, y: i64| -> u8 {
        if x < 0 || y < 0 {
            b' '
        } else {
            grid.get(y as usize)
                .and_then(|row| row.get(x as usize))
                .copied()
                .unwrap_or(b' ')
        }
    };
    let (mut x, mut y, mut dx, mut dy, mut steps) = (entrances[0] as i64, 0, 0, 1, 0);
    let mut letters = String::new();
    let mut seen = HashSet::new();
    while at(x, y) != b' ' {
        assert!(seen.insert((x, y, dx, dy)), "Cyclic path");
        let cell = at(x, y);
        if cell.is_ascii_alphabetic() {
            letters.push(cell as char);
        } else if cell == b'+' {
            let turns: Vec<_> = [(dy, dx), (-dy, -dx)]
                .iter()
                .copied()
                .filter(|(a, b)| at(x + a, y + b) != b' ')
                .collect();
            assert_eq!(turns.len(), 1, "Ambiguous junction");
            (dx, dy) = turns[0];
        } else {
            assert!(cell == b'|' || cell == b'-');
        }
        x += dx;
        y += dy;
        steps += 1;
    }
    (letters, steps)
}
