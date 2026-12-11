pub fn solve(s: &str, part: u8) -> String {
    let values: Vec<i128> = s
        .lines()
        .map(|l| {
            l.parse::<i128>()
                .unwrap()
                .checked_mul(if part == 1 { 1 } else { 811589153 })
                .expect("decryption multiplication overflow")
        })
        .collect();
    let n = values.len();
    assert!(n > 1 && values.iter().filter(|&&v| v == 0).count() == 1);
    let mut order: Vec<_> = (0..n).collect();
    for _ in 0..if part == 1 { 1 } else { 10 } {
        for (id, value) in values.iter().enumerate() {
            let old = order.iter().position(|&i| i == id).unwrap();
            order.remove(old);
            let at = (old as i128 + value.rem_euclid((n - 1) as i128)).rem_euclid((n - 1) as i128)
                as usize;
            order.insert(at, id);
        }
    }
    let zero = order.iter().position(|&id| values[id] == 0).unwrap();
    [1000, 2000, 3000]
        .iter()
        .map(|&offset| values[order[(zero + offset) % n]])
        .sum::<i128>()
        .to_string()
}
