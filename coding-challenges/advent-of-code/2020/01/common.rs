pub fn solve(text: &str, part: usize) -> i64 {
    let ns: Vec<i64> = text
        .lines()
        .map(|s| {
            assert!(!s.is_empty() && s.bytes().all(|c| c.is_ascii_digit()));
            s.parse().expect("expense out of range")
        })
        .collect();
    for i in 0..ns.len() {
        for j in i + 1..ns.len() {
            if part == 1 && ns[i].checked_add(ns[j]) == Some(2020) {
                return ns[i].checked_mul(ns[j]).unwrap();
            }
            if part == 2 {
                for k in j + 1..ns.len() {
                    if ns[i].checked_add(ns[j]).and_then(|n| n.checked_add(ns[k])) == Some(2020) {
                        return ns[i]
                            .checked_mul(ns[j])
                            .and_then(|n| n.checked_mul(ns[k]))
                            .unwrap();
                    }
                }
            }
        }
    }
    panic!("no expense combination")
}
