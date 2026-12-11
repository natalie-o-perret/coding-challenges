pub fn solve(text: &str, part: u8) -> u64 {
    let text = text.trim().replace('\r', "");
    let (head, body) = text.split_once("\n\n").unwrap();
    let towels: Vec<_> = head.split(", ").collect();
    assert!(towels.iter().all(|t| !t.is_empty()));
    body.lines()
        .map(|d| {
            let mut dp = vec![0u64; d.len() + 1];
            dp[0] = 1;
            for i in 1..=d.len() {
                for t in &towels {
                    if i >= t.len() && &d.as_bytes()[i - t.len()..i] == t.as_bytes() {
                        dp[i] = dp[i].checked_add(dp[i - t.len()]).unwrap();
                    }
                }
            }
            if part == 1 {
                u64::from(dp[d.len()] > 0)
            } else {
                dp[d.len()]
            }
        })
        .try_fold(0u64, |a, b| a.checked_add(b))
        .unwrap()
}
