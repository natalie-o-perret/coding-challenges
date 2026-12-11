use std::collections::HashSet;
pub fn solve(s: &str, part: u8) -> String {
    let mut blocked = HashSet::new();
    for l in s.lines() {
        let points: Vec<_> = l
            .split(" -> ")
            .map(|v| {
                let (a, b) = v.split_once(',').unwrap();
                (a.parse::<i32>().unwrap(), b.parse::<i32>().unwrap())
            })
            .collect();
        for pair in points.windows(2) {
            let (mut x, mut y) = pair[0];
            let (a, b) = pair[1];
            assert!(x == a || y == b);
            let (dx, dy) = ((a - x).signum(), (b - y).signum());
            loop {
                blocked.insert((x, y));
                if (x, y) == (a, b) {
                    break;
                }
                x += dx;
                y += dy;
            }
        }
    }
    let bottom = blocked.iter().map(|p| p.1).max().unwrap();
    let floor = bottom + 2;
    let mut count = 0;
    while !blocked.contains(&(500, 0)) {
        let (mut x, mut y) = (500, 0);
        loop {
            if part == 1 && y > bottom {
                return count.to_string();
            }
            if let Some(next) = [x, x - 1, x + 1]
                .iter()
                .copied()
                .find(|&a| y + 1 < floor && !blocked.contains(&(a, y + 1)))
            {
                x = next;
                y += 1;
            } else {
                blocked.insert((x, y));
                count += 1;
                break;
            }
        }
    }
    count.to_string()
}
