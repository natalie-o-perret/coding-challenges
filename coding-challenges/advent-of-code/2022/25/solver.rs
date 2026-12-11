pub fn solve(s: &str, _part: u8) -> String {
    let mut total = 0i128;
    for line in s.lines() {
        let mut n = 0i128;
        for c in line.chars() {
            let v = match c {
                '2' => 2,
                '1' => 1,
                '0' => 0,
                '-' => -1,
                '=' => -2,
                _ => panic!("SNAFU digit"),
            };
            n = n
                .checked_mul(5)
                .and_then(|n| n.checked_add(v))
                .expect("SNAFU input overflow");
        }
        total = total.checked_add(n).expect("SNAFU sum overflow");
    }
    let mut digits = Vec::new();
    while total != 0 {
        let r = total.rem_euclid(5);
        let v = if r > 2 { r - 5 } else { r };
        digits.push(match v {
            -2 => '=',
            -1 => '-',
            0 => '0',
            1 => '1',
            2 => '2',
            _ => unreachable!(),
        });
        total = total.div_euclid(5) + if r > 2 { 1 } else { 0 };
    }
    if digits.is_empty() {
        "0".to_string()
    } else {
        digits.iter().rev().collect()
    }
}
