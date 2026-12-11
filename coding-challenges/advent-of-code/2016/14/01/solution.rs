#[path = "../../common/md5.rs"]
mod md5;
use std::{env, fs};
fn solve(source: &str, rounds: usize, needed: usize) -> usize {
    let salt = source.trim();
    assert!(!salt.is_empty() && rounds > 0 && needed > 0);
    let digest = |index: usize| {
        let mut value = format!("{salt}{index}");
        for _ in 0..rounds {
            value = md5::hex(&value);
        }
        let b = value.as_bytes();
        let (mut triple, mut mask) = (None, 0u16);
        for i in 0..b.len() - 2 {
            if b[i] != b[i + 1] || b[i] != b[i + 2] {
                continue;
            }
            let c = b"0123456789abcdef".iter().position(|&x| x == b[i]).unwrap();
            if triple.is_none() {
                triple = Some(c);
            }
            if i + 4 < b.len() && b[i] == b[i + 3] && b[i] == b[i + 4] {
                mask |= 1 << c;
            }
        }
        (triple, mask)
    };
    fn add(counts: &mut [i32; 16], mask: u16, delta: i32) {
        for (c, n) in counts.iter_mut().enumerate() {
            if mask & (1 << c) != 0 {
                *n += delta;
            }
        }
    }
    let mut window: Vec<_> = (0..1001).map(digest).collect();
    let mut counts = [0; 16];
    for v in &window[1..] {
        add(&mut counts, v.1, 1);
    }
    let mut found = 0;
    for i in 0.. {
        if window[i % 1001].0.is_some_and(|c| counts[c] > 0) {
            found += 1;
            if found == needed {
                return i;
            }
        }
        add(&mut counts, window[(i + 1) % 1001].1, -1);
        window[i % 1001] = digest(i + 1001);
        add(&mut counts, window[i % 1001].1, 1);
    }
    unreachable!()
}
fn main() {
    assert_eq!(solve("abc", 1, 1), 39);
    assert_eq!(solve("abc", 2017, 1), 10);
    println!(
        "Rust: {}",
        solve(
            &fs::read_to_string("../input.txt").unwrap(),
            if env::current_dir().unwrap().ends_with("02") {
                2017
            } else {
                1
            },
            64
        )
    );
}
