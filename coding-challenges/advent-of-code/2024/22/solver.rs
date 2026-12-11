pub fn step(mut n: u64) -> u64 {
    n = (n ^ (n << 6)) & 16777215;
    n = (n ^ (n >> 5)) & 16777215;
    (n ^ (n << 11)) & 16777215
}
pub fn solve(text: &str, part: u8) -> u64 {
    let mut totals = vec![0u64; 130321];
    let mut sum = 0u64;
    for token in text.split_whitespace() {
        let mut n: u64 = token.parse().unwrap();
        let mut prev = (n % 10) as i32;
        let mut key = 0usize;
        let mut seen = vec![false; 130321];
        for i in 0..2000 {
            n = step(n);
            let price = (n % 10) as i32;
            key = (key % 6859) * 19 + (price - prev + 9) as usize;
            prev = price;
            if i >= 3 && !seen[key] {
                seen[key] = true;
                totals[key] += price as u64;
            }
        }
        sum = sum.checked_add(n).unwrap();
    }
    if part == 1 {
        sum
    } else {
        *totals.iter().max().unwrap()
    }
}
