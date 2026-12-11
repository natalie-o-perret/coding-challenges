pub fn solve(text: &str, part: usize) -> i64 {
    let mut group = if part == 1 { 0u32 } else { (1 << 26) - 1 };
    let mut people = 0;
    let mut total = 0;
    for line in text.lines().chain(std::iter::once("")) {
        if line.is_empty() {
            if people > 0 {
                total += i64::from(group.count_ones());
            }
            group = if part == 1 { 0 } else { (1 << 26) - 1 };
            people = 0;
        } else {
            assert!(line.bytes().all(|c| c.is_ascii_lowercase()));
            let mask = line.bytes().fold(0, |m, c| m | (1 << (c - b'a')));
            group = if part == 1 {
                group | mask
            } else {
                group & mask
            };
            people += 1;
        }
    }
    total
}
