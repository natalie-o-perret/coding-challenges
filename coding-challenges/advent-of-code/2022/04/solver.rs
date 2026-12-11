pub fn solve(s: &str, part: u8) -> String {
    s.lines()
        .filter(|l| {
            let v: Vec<i64> = l.split(['-', ',']).map(|n| n.parse().unwrap()).collect();
            assert_eq!(v.len(), 4);
            let (a, b, c, d) = (v[0], v[1], v[2], v[3]);
            assert!(a <= b && c <= d);
            if part == 1 {
                a <= c && d <= b || c <= a && b <= d
            } else {
                a.max(c) <= b.min(d)
            }
        })
        .count()
        .to_string()
}
