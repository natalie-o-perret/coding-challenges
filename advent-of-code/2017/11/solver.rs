pub fn solve(source: &str, part: usize) -> i64 {
    let (mut x, mut y, mut peak): (i64, i64, i64) = (0, 0, 0);
    for step in source.trim().split(',') {
        let (dx, dy) = match step {
            "n" => (0, 1),
            "ne" => (1, 0),
            "se" => (1, -1),
            "s" => (0, -1),
            "sw" => (-1, 0),
            "nw" => (-1, 1),
            _ => panic!("invalid direction"),
        };
        x += dx;
        y += dy;
        peak = peak.max(x.abs()).max(y.abs()).max((x + y).abs());
    }
    if part == 1 {
        x.abs().max(y.abs()).max((x + y).abs())
    } else {
        peak
    }
}
