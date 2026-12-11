use std::fs;

fn high_score(players: usize, last: usize) -> u64 {
    assert!(players > 0);
    let mut before = vec![0; last.checked_add(1).unwrap()];
    let mut after = vec![0; last + 1];
    let mut scores = vec![0u64; players];
    let mut current = 0;
    for marble in 1..=last {
        if marble % 23 != 0 {
            let left = after[current];
            let right = after[left];
            before[marble] = left;
            after[marble] = right;
            after[left] = marble;
            before[right] = marble;
            current = marble;
        } else {
            for _ in 0..7 {
                current = before[current];
            }
            let player = (marble - 1) % players;
            scores[player] = scores[player]
                .checked_add((marble + current) as u64)
                .unwrap();
            after[before[current]] = after[current];
            before[after[current]] = before[current];
            current = after[current];
        }
    }
    *scores.iter().max().unwrap()
}
fn solve(source: &str) -> u64 {
    let fields: Vec<_> = source.split_whitespace().collect();
    assert!(
        fields.len() == 8
            && fields[1..6] == ["players;", "last", "marble", "is", "worth"]
            && fields[7] == "points"
    );
    high_score(
        fields[0].parse().unwrap(),
        fields[6]
            .parse::<usize>()
            .unwrap()
            .checked_mul(100)
            .unwrap(),
    )
}
fn main() {
    assert_eq!(high_score(9, 25), 32);
    assert_eq!(high_score(10, 1618), 8317);
    assert_eq!(high_score(13, 7999), 146373);
    assert_eq!(solve("9 players; last marble is worth 25 points"), 22563);
    println!(
        "Rust: {}",
        solve(&fs::read_to_string("../input.txt").unwrap())
    );
}
