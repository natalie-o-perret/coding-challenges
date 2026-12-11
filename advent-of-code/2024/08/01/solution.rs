fn grid(s: &str) -> Vec<Vec<u8>> {
    let g: Vec<_> = s.lines().map(|l| l.as_bytes().to_vec()).collect();
    assert!(
        !g.is_empty() && !g[0].is_empty() && g.iter().all(|r| r.len() == g[0].len()),
        "ragged grid"
    );
    g
}
fn gcd(a: i32, b: i32) -> i32 {
    if b == 0 {
        a
    } else {
        gcd(b, a % b)
    }
}
fn solve(source: &str, part2: bool) -> i128 {
    let g = grid(source);
    let h = g.len() as i32;
    let w = g[0].len() as i32;
    let mut groups = std::collections::HashMap::<u8, Vec<(i32, i32)>>::new();
    let mut found = std::collections::HashSet::new();
    for (y, r) in g.iter().enumerate() {
        for (x, &c) in r.iter().enumerate() {
            if c != b'.' {
                groups.entry(c).or_default().push((x as i32, y as i32));
            }
        }
    }
    for points in groups.values() {
        for &(ax, ay) in points {
            for &(bx, by) in points {
                if (ax, ay) == (bx, by) {
                    continue;
                }
                let divisor = if part2 {
                    gcd((bx - ax).abs(), (by - ay).abs())
                } else {
                    1
                };
                let (dx, dy) = ((bx - ax) / divisor, (by - ay) / divisor);
                let (mut x, mut y) = if part2 { (ax, ay) } else { (ax - dx, ay - dy) };
                while x >= 0 && x < w && y >= 0 && y < h {
                    found.insert((x, y));
                    if !part2 {
                        break;
                    }
                    x -= dx;
                    y -= dy;
                }
            }
        }
    }
    found.len() as i128
}

fn main() {
    assert_eq!(solve("A....\n.....\n..A..\n.....\n....A\n", false), 2);
    assert_eq!(solve("A....\n.....\n..A..\n.....\n....A\n", true), 5);
    let s = std::fs::read_to_string("../input.txt").expect("read input");
    println!("Rust: {}", solve(&s, false));
}
