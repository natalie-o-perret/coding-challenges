pub fn solve(text: &str, part: usize) -> i64 {
    let rows: Vec<&[u8]> = text.lines().map(str::as_bytes).collect();
    assert!(!rows.is_empty() && !rows[0].is_empty());
    assert!(rows
        .iter()
        .all(|r| r.len() == rows[0].len() && r.iter().all(|c| *c == b'.' || *c == b'#')));
    let trees = |dx: usize, dy: usize| -> i64 {
        (dy..rows.len())
            .step_by(dy)
            .filter(|&y| rows[y][(y / dy * dx) % rows[0].len()] == b'#')
            .count() as i64
    };
    if part == 1 {
        trees(3, 1)
    } else {
        [(1, 1), (3, 1), (5, 1), (7, 1), (1, 2)]
            .iter()
            .map(|&(x, y)| trees(x, y))
            .try_fold(1i64, |a, b| a.checked_mul(b))
            .unwrap()
    }
}
