fn solve(s: &str, part: u8) -> String {
    let rows: Vec<&[u8]> = s.trim().lines().map(str::as_bytes).collect();
    assert!(!rows.is_empty() && !rows[0].is_empty());
    let w = rows[0].len();
    assert!(rows
        .iter()
        .all(|r| r.len() == w && r.iter().all(u8::is_ascii_lowercase)));
    (0..w)
        .map(|j| {
            let mut counts = [0usize; 26];
            for r in &rows {
                counts[(r[j] - b'a') as usize] += 1;
            }
            let best = (0..26)
                .filter(|i| counts[*i] > 0)
                .min_by_key(|i| {
                    (
                        if part == 1 {
                            -(counts[*i] as i64)
                        } else {
                            counts[*i] as i64
                        },
                        *i,
                    )
                })
                .unwrap();
            (b'a' + best as u8) as char
        })
        .collect()
}
fn main() {
    assert_eq!(solve("eedadn\ndrvtee\neandsr\nraavrd\natevrs\ntsrnev\nsdttsa\nrasrtv\nnssdts\nntnada\nsvetve\ntesnvt\nvntsnd\nvrdear\ndvrsen\nenarar",1),["easter","advent"][1 as usize-1]);
    let input = std::fs::read_to_string("../input.txt").unwrap();
    println!("Rust: {}", solve(&input, 1));
}
