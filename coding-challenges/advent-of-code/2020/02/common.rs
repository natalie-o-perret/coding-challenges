pub fn solve(text: &str, part: usize) -> i64 {
    text.lines()
        .filter(|line| {
            let (policy, password) = line.split_once(": ").expect("invalid policy");
            let (bounds, letter) = policy.split_once(' ').expect("invalid policy");
            let (lo, hi) = bounds.split_once('-').expect("invalid bounds");
            assert!(
                lo.bytes().all(|c| c.is_ascii_digit()) && hi.bytes().all(|c| c.is_ascii_digit())
            );
            let lo: usize = lo.parse().unwrap();
            let hi: usize = hi.parse().unwrap();
            assert!(letter.len() == 1 && letter.as_bytes()[0].is_ascii_lowercase());
            assert!(!password.is_empty() && password.bytes().all(|c| c.is_ascii_lowercase()));
            assert!(lo > 0 && lo <= hi && (part == 1 || hi <= password.len()));
            let c = letter.as_bytes()[0];
            if part == 1 {
                let count = password.bytes().filter(|&b| b == c).count();
                lo <= count && count <= hi
            } else {
                (password.as_bytes()[lo - 1] == c) != (password.as_bytes()[hi - 1] == c)
            }
        })
        .count() as i64
}
