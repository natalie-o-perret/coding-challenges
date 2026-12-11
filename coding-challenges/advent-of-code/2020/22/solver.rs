use std::collections::{HashSet, VecDeque};
fn game(mut left: VecDeque<u64>, mut right: VecDeque<u64>, recursive: bool) -> (u8, VecDeque<u64>) {
    let mut seen = HashSet::new();
    while !left.is_empty() && !right.is_empty() {
        if !seen.insert((left.clone(), right.clone())) {
            assert!(recursive, "Non-terminating ordinary combat");
            return (1, left);
        }
        let a = left.pop_front().unwrap();
        let b = right.pop_front().unwrap();
        let winner = if recursive && a <= left.len() as u64 && b <= right.len() as u64 {
            game(
                left.iter().take(a as usize).copied().collect(),
                right.iter().take(b as usize).copied().collect(),
                true,
            )
            .0
        } else if a > b {
            1
        } else {
            2
        };
        if winner == 1 {
            left.extend([a, b]);
        } else {
            right.extend([b, a]);
        }
    }
    if right.is_empty() {
        (1, left)
    } else {
        (2, right)
    }
}
pub fn solve(source: &str, part: u8) -> String {
    let normalized = source.replace("\r\n", "\n");
    let blocks: Vec<_> = normalized.trim().split("\n\n").collect();
    assert_eq!(blocks.len(), 2);
    let mut decks = Vec::new();
    let mut all = HashSet::new();
    for (i, block) in blocks.iter().enumerate() {
        let mut lines = block.lines();
        assert_eq!(lines.next().unwrap(), format!("Player {}:", i + 1));
        let deck: VecDeque<u64> = lines
            .map(|s| {
                assert!(!s.is_empty() && s.bytes().all(|c| c.is_ascii_digit()));
                let n = s.parse().unwrap();
                assert!(n > 0 && all.insert(n));
                n
            })
            .collect();
        assert!(!deck.is_empty());
        decks.push(deck);
    }
    let (_, deck) = game(decks.remove(0), decks.remove(0), part == 2);
    deck.iter()
        .rev()
        .enumerate()
        .map(|(i, &card)| (i as u128 + 1) * u128::from(card))
        .sum::<u128>()
        .to_string()
}
pub fn check() {
    let text = "Player 1:\n9\n2\n6\n3\n1\n\nPlayer 2:\n5\n8\n4\n7\n10";
    assert_eq!(solve(text, 1), "306");
    assert_eq!(solve(text, 2), "291");
    assert_eq!(
        game(VecDeque::from([43, 19]), VecDeque::from([2, 29, 14]), true).0,
        1
    );
}
