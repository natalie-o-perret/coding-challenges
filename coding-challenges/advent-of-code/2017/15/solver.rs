pub fn judge(mut a: u64, mut b: u64, pairs: usize, ma: u64, mb: u64) -> i64 {
    let mut matches = 0;
    for _ in 0..pairs {
        loop {
            a = a * 16807 % 2147483647;
            if a % ma == 0 {
                break;
            }
        }
        loop {
            b = b * 48271 % 2147483647;
            if b % mb == 0 {
                break;
            }
        }
        if a & 65535 == b & 65535 {
            matches += 1;
        }
    }
    matches
}
pub fn solve(source: &str, part: usize) -> i64 {
    let lines: Vec<_> = source.trim().lines().collect();
    assert_eq!(lines.len(), 2);
    let seeds: Vec<u64> = lines
        .iter()
        .enumerate()
        .map(|(i, line)| {
            let prefix = format!("Generator {} starts with ", (b'A' + i as u8) as char);
            let n = line.strip_prefix(&prefix).unwrap().trim().parse().unwrap();
            assert!(n > 0 && n < 2147483647);
            n
        })
        .collect();
    if part == 1 {
        judge(seeds[0], seeds[1], 40_000_000, 1, 1)
    } else {
        judge(seeds[0], seeds[1], 5_000_000, 4, 8)
    }
}
