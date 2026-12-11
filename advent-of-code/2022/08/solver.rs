pub fn solve(s: &str, part: u8) -> String {
    let grid: Vec<_> = s.lines().map(str::as_bytes).collect();
    let (h, w) = (grid.len() as i32, grid[0].len() as i32);
    assert!(grid
        .iter()
        .all(|r| r.len() == w as usize && r.iter().all(u8::is_ascii_digit)));
    let (mut visible, mut best) = (0, 0);
    for y in 0..h {
        for x in 0..w {
            let (mut score, mut seen) = (1, false);
            for (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)] {
                let (mut a, mut b, mut distance) = (x + dx, y + dy, 0);
                while a >= 0 && a < w && b >= 0 && b < h {
                    distance += 1;
                    if grid[b as usize][a as usize] >= grid[y as usize][x as usize] {
                        break;
                    }
                    a += dx;
                    b += dy;
                }
                if a < 0 || a >= w || b < 0 || b >= h {
                    seen = true;
                }
                score *= distance;
            }
            visible += i32::from(seen);
            best = best.max(score);
        }
    }
    if part == 1 { visible } else { best }.to_string()
}
