fn grid(s: &str) -> Vec<Vec<u8>> {
    let g: Vec<_> = s.lines().map(|l| l.as_bytes().to_vec()).collect();
    assert!(
        !g.is_empty() && !g[0].is_empty() && g.iter().all(|r| r.len() == g[0].len()),
        "ragged grid"
    );
    g
}
fn walk(
    g: &[Vec<u8>],
    start: (i32, i32),
    block: Option<(i32, i32)>,
) -> (bool, std::collections::HashSet<(i32, i32)>) {
    let h = g.len() as i32;
    let w = g[0].len() as i32;
    let (mut x, mut y) = start;
    let mut d = 0;
    let dirs = [(0, -1), (1, 0), (0, 1), (-1, 0)];
    let mut seen = std::collections::HashSet::new();
    let mut visited = std::collections::HashSet::new();
    while x >= 0 && x < w && y >= 0 && y < h {
        if !seen.insert((x, y, d)) {
            return (true, visited);
        }
        visited.insert((x, y));
        let (dx, dy) = dirs[d];
        let (nx, ny) = (x + dx, y + dy);
        if block == Some((nx, ny))
            || nx >= 0 && nx < w && ny >= 0 && ny < h && g[ny as usize][nx as usize] == b'#'
        {
            d = (d + 1) % 4;
        } else {
            x = nx;
            y = ny;
        }
    }
    (false, visited)
}
fn solve(source: &str, part2: bool) -> i128 {
    let g = grid(source);
    let mut starts = Vec::new();
    for (y, r) in g.iter().enumerate() {
        for (x, &c) in r.iter().enumerate() {
            assert!(b".#^".contains(&c), "invalid cell");
            if c == b'^' {
                starts.push((x as i32, y as i32));
            }
        }
    }
    assert_eq!(starts.len(), 1, "expected one guard");
    let (loops, visited) = walk(&g, starts[0], None);
    if !part2 {
        return visited.len() as i128;
    }
    let mut total = 0;
    for (y, r) in g.iter().enumerate() {
        for (x, &c) in r.iter().enumerate() {
            let p = (x as i32, y as i32);
            if c == b'.'
                && if visited.contains(&p) {
                    walk(&g, starts[0], Some(p)).0
                } else {
                    loops
                }
            {
                total += 1;
            }
        }
    }
    total
}

fn main() {
    assert_eq!(
        solve("......\n.#..#.\n.....#\n.^.#..\n#.....\n...#..\n", false),
        8
    );
    assert_eq!(
        solve("......\n.#..#.\n.....#\n.^.#..\n#.....\n...#..\n", true),
        2
    );
    let s = std::fs::read_to_string("../input.txt").expect("read input");
    println!("Rust: {}", solve(&s, false));
}
