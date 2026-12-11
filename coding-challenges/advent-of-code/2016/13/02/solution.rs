use std::{
    collections::{HashSet, VecDeque},
    env, fs,
};
fn solve(favourite: i64, target: (i64, i64), reachable: bool) -> usize {
    assert!(favourite >= 0);
    let mut seen = HashSet::from([(1, 1)]);
    let mut queue = VecDeque::from([(1, 1, 0)]);
    while let Some((x, y, d)) = queue.pop_front() {
        if !reachable && (x, y) == target {
            return d;
        }
        if reachable && d == 50 {
            continue;
        }
        for (a, b) in [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)] {
            if a < 0 || b < 0 || seen.contains(&(a, b)) {
                continue;
            }
            if (a * a + 3 * a + 2 * a * b + b + b * b + favourite).count_ones() % 2 == 0 {
                seen.insert((a, b));
                queue.push_back((a, b, d + 1));
            }
        }
    }
    assert!(reachable, "Unreachable target");
    seen.len()
}
fn main() {
    assert_eq!(solve(10, (7, 4), false), 11);
    assert_eq!(solve(10, (7, 4), true), 151);
    println!(
        "Rust: {}",
        solve(
            fs::read_to_string("../input.txt")
                .unwrap()
                .trim()
                .parse()
                .unwrap(),
            (31, 39),
            env::current_dir().unwrap().ends_with("02")
        )
    );
}
