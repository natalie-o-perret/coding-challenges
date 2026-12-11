use std::fs;

fn visit(capacities: &[usize], remaining: usize, used: usize, counts: &mut [u64]) {
    match capacities.split_first() {
        None => {
            if remaining == 0 {
                counts[used] += 1;
            }
        }
        Some((&capacity, rest)) => {
            visit(rest, remaining, used, counts);
            if capacity <= remaining {
                visit(rest, remaining - capacity, used + 1, counts);
            }
        }
    }
}

fn solve(source: &str, target: usize) -> (u64, u64) {
    let capacities: Vec<usize> = source
        .lines()
        .map(str::trim)
        .filter(|s| !s.is_empty())
        .map(|s| s.parse().expect("Invalid capacity"))
        .collect();
    let mut counts = vec![0; capacities.len() + 1];
    visit(&capacities, target, 0, &mut counts);
    (
        counts.iter().sum(),
        counts.iter().copied().find(|&n| n > 0).unwrap_or(0),
    )
}

fn main() {
    assert_eq!(solve("20\n15\n10\n5\n5", 25), (4, 3));
    assert_eq!(solve("100\n50\n50\n75\n75\n150", 150), (4, 1));
    assert_eq!(solve("5\n5", 5), (2, 2));
    assert_eq!(solve("5", 6), (0, 0));
    assert_eq!(solve("", 0), (1, 1));
    assert_eq!(solve("0", 0), (2, 1));
    println!(
        "Rust: {}",
        solve(
            &fs::read_to_string("../input.txt").expect("Cannot read input"),
            150
        )
        .1
    );
}
