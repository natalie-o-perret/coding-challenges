pub fn solve(s: &str, part: u8) -> String {
    s.lines()
        .map(|line| {
            let w: Vec<_> = line.split_whitespace().collect();
            assert_eq!(w.len(), 2);
            let a = i32::from(w[0].as_bytes()[0]) - i32::from(b'A');
            let code = i32::from(w[1].as_bytes()[0]) - i32::from(b'X');
            assert!((0..3).contains(&a) && (0..3).contains(&code));
            let m = if part == 1 { code } else { (a + code + 2) % 3 };
            m + 1
                + if m == a {
                    3
                } else if (m - a + 3) % 3 == 1 {
                    6
                } else {
                    0
                }
        })
        .sum::<i32>()
        .to_string()
}
