fn solve(source: &str, part: u8) -> String {
    let n: i64 = source.trim().parse().unwrap();
    assert!(n > 0);
    if part == 1 {
        let mut r = 0_i64;
        while (2 * r + 1).pow(2) < n {
            r += 1;
        }
        return (if r == 0 {
            0
        } else {
            r + (((2 * r + 1).pow(2) - n) % (2 * r) - r).abs()
        })
        .to_string();
    }
    let mut cells = std::collections::HashMap::from([((0_i64, 0_i64), 1_i64)]);
    let (mut x, mut y, mut length) = (0, 0, 1);
    loop {
        for (d, (dx, dy)) in [(1, 0), (0, 1), (-1, 0), (0, -1)].iter().enumerate() {
            for _ in 0..length {
                x += dx;
                y += dy;
                let mut sum = 0;
                for ox in -1..=1 {
                    for oy in -1..=1 {
                        sum += cells.get(&(x + ox, y + oy)).copied().unwrap_or(0);
                    }
                }
                if sum > n {
                    return sum.to_string();
                }
                cells.insert((x, y), sum);
            }
            if d % 2 == 1 {
                length += 1;
            }
        }
    }
}
fn main() {
    assert_eq!(solve("1", 2), "2");
    assert_eq!(solve("12", 2), "23");
    assert_eq!(solve("23", 2), "25");
    let input = std::fs::read_to_string("../input.txt").unwrap();
    println!("Rust: {}", solve(&input, 2));
}
