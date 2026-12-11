fn solve(source: &str, rows: usize) -> u64 {
    let text = source.trim().as_bytes();
    assert!(!text.is_empty() && text.iter().all(|&c| c == b'.' || c == b'^'));
    let mut row = vec![0u64; text.len().div_ceil(64)];
    for (i, &c) in text.iter().enumerate() {
        if c == b'^' {
            row[i / 64] |= 1 << (i % 64);
        }
    }
    let mut next = row.clone();
    let mask = u64::MAX >> ((64 - text.len() % 64) % 64);
    let mut safe = 0;
    for _ in 0..rows {
        safe += text.len() as u64 - row.iter().map(|w| w.count_ones() as u64).sum::<u64>();
        for i in 0..row.len() {
            let left = (row[i] << 1) | if i > 0 { row[i - 1] >> 63 } else { 0 };
            let right = (row[i] >> 1)
                | if i + 1 < row.len() {
                    row[i + 1] << 63
                } else {
                    0
                };
            next[i] = left ^ right;
        }
        *next.last_mut().unwrap() &= mask;
        std::mem::swap(&mut row, &mut next);
    }
    safe
}
fn main() {
    assert_eq!(solve(".^^.^.^^^^", 10), 38);
    assert_eq!(solve("^", 2), 1);
    assert_eq!(solve(&format!("^{}^", ".".repeat(63)), 2), 126);
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap(), 400000)
    );
}
