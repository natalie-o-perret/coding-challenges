use std::{env, fs};
fn solve(source: &str, recursive: bool) -> u64 {
    fn length(text: &[u8], recursive: bool) -> u64 {
        let (mut i, mut total) = (0, 0u64);
        while i < text.len() {
            if text[i] != b'(' {
                total += 1;
                i += 1;
                continue;
            }
            let close = i + text[i..]
                .iter()
                .position(|&b| b == b')')
                .expect("Invalid marker");
            let fields: Vec<_> = std::str::from_utf8(&text[i + 1..close])
                .unwrap()
                .split('x')
                .collect();
            assert_eq!(fields.len(), 2);
            let size: usize = fields[0].parse().unwrap();
            let count: u64 = fields[1].parse().unwrap();
            let next = close + 1 + size;
            assert!(next <= text.len());
            total = total
                .checked_add(
                    count
                        .checked_mul(if recursive {
                            length(&text[close + 1..next], true)
                        } else {
                            size as u64
                        })
                        .unwrap(),
                )
                .unwrap();
            i = next;
        }
        total
    }
    let text: String = source.chars().filter(|c| !c.is_whitespace()).collect();
    length(text.as_bytes(), recursive)
}
fn main() {
    assert_eq!(solve("X(8x2)(3x3)ABCY", false), 18);
    assert_eq!(solve("X(8x2)(3x3)ABCY", true), 20);
    println!(
        "Rust: {}",
        solve(
            &fs::read_to_string("../input.txt").unwrap(),
            env::current_dir().unwrap().ends_with("02")
        )
    );
}
