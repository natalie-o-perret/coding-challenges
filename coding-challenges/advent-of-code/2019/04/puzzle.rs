pub fn valid(number: u32, part: u8) -> bool {
    let s = number.to_string();
    let d = s.as_bytes();
    if d.len() != 6 || d.windows(2).any(|p| p[0] > p[1]) {
        return false;
    }
    let (mut i, mut pair) = (0, false);
    while i < d.len() {
        let mut j = i + 1;
        while j < d.len() && d[j] == d[i] {
            j += 1;
        }
        if if part == 1 { j - i >= 2 } else { j - i == 2 } {
            pair = true;
        }
        i = j;
    }
    pair
}
pub fn solve(text: &str, part: u8) -> i64 {
    let (a, b) = text.trim().split_once('-').unwrap();
    let lo: u32 = a.parse().unwrap();
    let hi: u32 = b.parse().unwrap();
    assert!(100000 <= lo && lo <= hi && hi <= 999999);
    (lo..=hi).filter(|&n| valid(n, part)).count() as i64
}
pub fn check() -> bool {
    valid(111111, 1)
        && !valid(223450, 1)
        && !valid(123789, 1)
        && !valid(111111, 2)
        && valid(112233, 2)
        && valid(111122, 2)
        && !valid(123444, 2)
}
