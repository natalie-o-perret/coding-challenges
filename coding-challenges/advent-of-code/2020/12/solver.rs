pub fn solve(source: &str, part: u8) -> i128 {
    assert!(!source.trim().is_empty());
    let (mut x, mut y) = (0i128, 0i128);
    let (mut dx, mut dy) = if part == 1 { (1i128, 0i128) } else { (10, 1) };
    for line in source.trim().lines() {
        assert!(line.len() > 1 && line[1..].bytes().all(|c| c.is_ascii_digit()));
        let n: i128 = line[1..].parse().unwrap();
        match line.as_bytes()[0] {
            b'L' | b'R' => {
                assert_eq!(n % 90, 0);
                let turns = (if line.as_bytes()[0] == b'L' {
                    n / 90
                } else {
                    -n / 90
                })
                .rem_euclid(4);
                for _ in 0..turns {
                    (dx, dy) = (dy.checked_neg().unwrap(), dx);
                }
            }
            b'F' => {
                x = x.checked_add(n.checked_mul(dx).unwrap()).unwrap();
                y = y.checked_add(n.checked_mul(dy).unwrap()).unwrap();
            }
            op => {
                let (a, b) = match op {
                    b'N' => (0, n),
                    b'S' => (0, -n),
                    b'E' => (n, 0),
                    b'W' => (-n, 0),
                    _ => panic!("Invalid instruction"),
                };
                if part == 1 {
                    x = x.checked_add(a).unwrap();
                    y = y.checked_add(b).unwrap();
                } else {
                    dx = dx.checked_add(a).unwrap();
                    dy = dy.checked_add(b).unwrap();
                }
            }
        }
    }
    x.checked_abs()
        .unwrap()
        .checked_add(y.checked_abs().unwrap())
        .unwrap()
}
pub fn check() {
    let s = "F10\nN3\nF7\nR90\nF11";
    assert_eq!(solve(s, 1), 25);
    assert_eq!(solve(s, 2), 286);
    assert_eq!(solve("L450\nF2", 1), 2);
}
