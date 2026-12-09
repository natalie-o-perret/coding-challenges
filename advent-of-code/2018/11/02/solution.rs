use std::fs;

fn best_square(serial: i64, maximum: usize) -> String {
    assert!(serial >= 0);
    let mut sat = vec![0i32; 301 * 301];
    for y in 1..=300 {
        for x in 1..=300 {
            let rack = (x + 10) as i64;
            let power = (rack
                .checked_mul(y as i64)
                .unwrap()
                .checked_add(serial)
                .unwrap()
                .checked_mul(rack)
                .unwrap()
                / 100
                % 10) as i32
                - 5;
            let i = y * 301 + x;
            sat[i] = power + sat[i - 301] + sat[i - 1] - sat[i - 302];
        }
    }
    let mut best = i32::MIN;
    let mut answer = (0, 0, 0);
    for size in (if maximum == 3 { 3 } else { 1 })..=maximum {
        for y in size..=300 {
            for x in size..=300 {
                let i = y * 301 + x;
                let power = sat[i] - sat[i - size * 301] - sat[i - size] + sat[i - size * 302];
                if power > best {
                    best = power;
                    answer = (x - size + 1, y - size + 1, size);
                }
            }
        }
    }
    if maximum == 3 {
        format!("{},{}", answer.0, answer.1)
    } else {
        format!("{},{},{}", answer.0, answer.1, answer.2)
    }
}
fn solve(source: &str) -> String {
    best_square(source.trim().parse().unwrap(), 300)
}
fn main() {
    assert_eq!(best_square(18, 3), "33,45");
    assert_eq!(solve("18"), "90,269,16");
    assert_eq!(solve("42"), "232,251,12");
    println!(
        "Rust: {}",
        solve(&fs::read_to_string("../input.txt").unwrap())
    );
}
