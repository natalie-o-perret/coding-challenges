fn gcd(mut a: i128, mut b: i128) -> i128 {
    while b != 0 {
        (a, b) = (b, a % b);
    }
    a
}
fn inverse(a: i128, m: i128) -> i128 {
    let (mut r, mut s, mut x, mut y) = (a, m, 1i128, 0i128);
    while s != 0 {
        let q = r / s;
        (r, s) = (s, r - q * s);
        (x, y) = (y, x.checked_sub(q.checked_mul(y).unwrap()).unwrap());
    }
    assert_eq!(r, 1);
    x.rem_euclid(m)
}
pub fn solve(source: &str, part: u8) -> i128 {
    let lines: Vec<_> = source.trim().lines().collect();
    assert_eq!(lines.len(), 2);
    assert!(!lines[0].is_empty() && lines[0].bytes().all(|c| c.is_ascii_digit()));
    let time: i128 = lines[0].parse().unwrap();
    let mut buses = Vec::new();
    for (offset, s) in lines[1].split(',').enumerate() {
        if s == "x" {
            continue;
        }
        assert!(!s.is_empty() && s.bytes().all(|c| c.is_ascii_digit()));
        let n: i128 = s.parse().unwrap();
        assert!(n > 0);
        buses.push((offset as i128, n));
    }
    assert!(!buses.is_empty());
    if part == 1 {
        let (wait, bus) = buses
            .iter()
            .map(|&(_, b)| ((-time).rem_euclid(b), b))
            .min()
            .unwrap();
        return wait.checked_mul(bus).unwrap();
    }
    let (mut t, mut period) = (0i128, 1i128);
    for (offset, bus) in buses {
        let g = gcd(period, bus);
        let delta = (-offset).checked_sub(t).unwrap();
        assert_eq!(delta % g, 0, "Inconsistent schedule");
        let modulus = bus / g;
        let step = if modulus == 1 {
            0
        } else {
            (delta / g)
                .rem_euclid(modulus)
                .checked_mul(inverse((period / g) % modulus, modulus))
                .unwrap()
                .rem_euclid(modulus)
        };
        t = t.checked_add(period.checked_mul(step).unwrap()).unwrap();
        period = period.checked_mul(modulus).unwrap();
        t = t.rem_euclid(period);
    }
    t
}
pub fn check() {
    let s = "939\n7,13,x,x,59,x,31,19";
    assert_eq!(solve(s, 1), 295);
    assert_eq!(solve(s, 2), 1068781);
    assert_eq!(solve("0\n6,x,8", 2), 6);
    assert_eq!(solve("10\n5,7", 1), 0);
}
