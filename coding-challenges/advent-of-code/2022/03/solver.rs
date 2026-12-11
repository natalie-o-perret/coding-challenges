use std::collections::HashSet;
pub fn solve(s: &str, part: u8) -> String {
    let lines: Vec<_> = s.lines().collect();
    let groups: Vec<Vec<&str>> = if part == 1 {
        lines
            .iter()
            .map(|l| {
                assert_eq!(l.len() % 2, 0);
                vec![&l[..l.len() / 2], &l[l.len() / 2..]]
            })
            .collect()
    } else {
        assert_eq!(lines.len() % 3, 0);
        lines.chunks(3).map(|g| g.to_vec()).collect()
    };
    groups
        .iter()
        .map(|g| {
            let mut common: HashSet<u8> = g[0].bytes().collect();
            for l in &g[1..] {
                common.retain(|c| l.as_bytes().contains(c));
            }
            assert_eq!(common.len(), 1);
            let c = *common.iter().next().unwrap();
            if c.is_ascii_lowercase() {
                i32::from(c - b'a') + 1
            } else {
                assert!(c.is_ascii_uppercase());
                i32::from(c - b'A') + 27
            }
        })
        .sum::<i32>()
        .to_string()
}
