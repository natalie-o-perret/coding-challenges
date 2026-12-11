pub fn solve(source: &str, part: u8, preamble: usize) -> u128 {
    let a: Vec<u128> = source
        .trim()
        .lines()
        .map(|s| {
            assert!(!s.is_empty() && s.bytes().all(|c| c.is_ascii_digit()));
            let n = s.parse().unwrap();
            assert!(n > 0);
            n
        })
        .collect();
    assert!(preamble >= 2 && a.len() > preamble);
    let invalid = (preamble..a.len())
        .find_map(|i| {
            let valid =
                (i - preamble..i).any(|j| (j + 1..i).any(|k| a[j].checked_add(a[k]) == Some(a[i])));
            if valid {
                None
            } else {
                Some(a[i])
            }
        })
        .expect("No invalid number");
    if part == 1 {
        return invalid;
    }
    for start in 0..a.len() {
        let mut total = 0u128;
        for end in start..a.len() {
            total = total.checked_add(a[end]).unwrap();
            if total == invalid && end > start {
                let span = &a[start..=end];
                return span
                    .iter()
                    .min()
                    .unwrap()
                    .checked_add(*span.iter().max().unwrap())
                    .unwrap();
            }
            if total >= invalid {
                break;
            }
        }
    }
    panic!("No contiguous range")
}
pub fn check() {
    let s =
        "35\n20\n15\n25\n47\n40\n62\n55\n65\n95\n102\n117\n150\n182\n127\n219\n299\n277\n309\n576";
    assert_eq!(solve(s, 1, 5), 127);
    assert_eq!(solve(s, 2, 5), 62);
    assert_eq!(solve("1\n2\n3\n4\n5\n10", 1, 5), 10);
}
