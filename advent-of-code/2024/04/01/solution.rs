fn grid(s: &str) -> Vec<Vec<u8>> {
    let g: Vec<_> = s.lines().map(|l| l.as_bytes().to_vec()).collect();
    assert!(
        !g.is_empty() && !g[0].is_empty() && g.iter().all(|r| r.len() == g[0].len()),
        "ragged grid"
    );
    g
}
fn solve(source: &str, part2: bool) -> i128 {
    let g = grid(source);
    let h = g.len() as i32;
    let w = g[0].len() as i32;
    let at = |x: i32, y: i32| {
        if x >= 0 && x < w && y >= 0 && y < h {
            g[y as usize][x as usize]
        } else {
            b'.'
        }
    };
    let pair = |a, b| a == b'M' && b == b'S' || a == b'S' && b == b'M';
    let mut total = 0;
    for y in 0..h {
        for x in 0..w {
            if part2 {
                if at(x, y) == b'A'
                    && pair(at(x - 1, y - 1), at(x + 1, y + 1))
                    && pair(at(x + 1, y - 1), at(x - 1, y + 1))
                {
                    total += 1;
                }
            } else {
                for dy in -1..=1 {
                    for dx in -1..=1 {
                        if (dx != 0 || dy != 0)
                            && (0..4).all(|i| at(x + i * dx, y + i * dy) == b"XMAS"[i as usize])
                        {
                            total += 1;
                        }
                    }
                }
            }
        }
    }
    total
}

fn main() {
    assert_eq!(
        solve(
            "XMAS...\nMM.....\nA.A....\nS..S...\n....M.S\n.....A.\n....M.S\n",
            false
        ),
        3
    );
    assert_eq!(
        solve(
            "XMAS...\nMM.....\nA.A....\nS..S...\n....M.S\n.....A.\n....M.S\n",
            true
        ),
        1
    );
    let s = std::fs::read_to_string("../input.txt").expect("read input");
    println!("Rust: {}", solve(&s, false));
}
