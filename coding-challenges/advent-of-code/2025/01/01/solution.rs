use std::fs;

fn password(source: &str, clicks: bool) -> i64 {
    let mut position = 50;
    let mut total: i64 = 0;
    for line in source.trim_end_matches(['\r', '\n']).lines() {
        let bytes = line.as_bytes();
        assert!(
            bytes.len() >= 2
                && matches!(bytes[0], b'L' | b'R')
                && bytes[1..].iter().all(u8::is_ascii_digit),
            "Invalid rotation"
        );
        let distance: i64 = line[1..].parse().expect("Distance exceeds signed 64 bits");
        let remainder = distance % 100;
        let extra = if bytes[0] == b'R' {
            position + remainder >= 100
        } else {
            position > 0 && remainder >= position
        };
        let crossings = distance / 100 + i64::from(extra);
        position = (position
            + if bytes[0] == b'R' {
                remainder
            } else {
                -remainder
            }
            + 100)
            % 100;
        total = total
            .checked_add(if clicks {
                crossings
            } else {
                i64::from(position == 0)
            })
            .expect("Password overflow");
    }
    total
}

fn main() {
    let example = "L50\nL100\nR200\nL0\nR1\nL101\nR1000";
    assert_eq!(password(example, false), 6);
    assert_eq!(password(example, true), 16);
    assert_eq!(password("L50\nL0\nR0\nL1\nR1", true), 2);
    assert_eq!(password("R1050", true), 11);
    assert_eq!(password("L1050", true), 11);
    assert_eq!(password("", true), 0);
    println!(
        "Rust: {}",
        password(&fs::read_to_string("../input.txt").unwrap(), false)
    );
}
