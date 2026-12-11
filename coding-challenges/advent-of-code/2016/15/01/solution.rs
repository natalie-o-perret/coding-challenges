use std::{env, fs};
fn gcd(a: u64, b: u64) -> u64 {
    if b == 0 {
        a
    } else {
        gcd(b, a % b)
    }
}
fn solve(text: &str, extra: bool) -> u64 {
    let mut discs = Vec::new();
    for (index, line) in text.trim().lines().enumerate() {
        let fields: Vec<_> = line.split_whitespace().collect();
        assert_eq!(fields.len(), 12);
        assert_eq!(
            (
                fields[0], fields[2], fields[4], fields[5], fields[6], fields[7], fields[8],
                fields[9], fields[10]
            ),
            (
                "Disc",
                "has",
                "positions;",
                "at",
                "time=0,",
                "it",
                "is",
                "at",
                "position"
            )
        );
        assert_eq!(
            fields[1]
                .strip_prefix('#')
                .unwrap()
                .parse::<usize>()
                .unwrap(),
            index + 1
        );
        let size: u64 = fields[3].parse().unwrap();
        let pos: u64 = fields[11].strip_suffix('.').unwrap().parse().unwrap();
        assert!(size > 0 && pos < size);
        discs.push((size, pos));
    }
    assert!(!discs.is_empty());
    if extra {
        discs.push((11, 0));
    }
    let (mut time, mut step) = (0u64, 1u64);
    for (i, (size, pos)) in discs.into_iter().enumerate() {
        let d = gcd(step, size);
        assert_eq!((time + i as u64 + 1 + pos) % d, 0, "No solution");
        while (time + i as u64 + 1 + pos) % size != 0 {
            time = time.checked_add(step).unwrap();
        }
        step = (step / d).checked_mul(size).unwrap();
    }
    time
}
fn main() {
    let sample="Disc #1 has 5 positions; at time=0, it is at position 4.\nDisc #2 has 2 positions; at time=0, it is at position 1.";
    assert_eq!(solve(sample, false), 5);
    assert_eq!(solve(sample, true), 85);
    println!(
        "Rust: {}",
        solve(
            &fs::read_to_string("../input.txt").unwrap(),
            env::current_dir().unwrap().ends_with("02")
        )
    );
}
