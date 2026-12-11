use std::collections::{BTreeSet, HashMap};
use std::fs;

fn maximum(weights: &[Vec<i64>]) -> i64 {
    fn search(weights: &[Vec<i64>], order: &mut [usize], depth: usize) -> i64 {
        if depth == order.len() {
            return (0..order.len())
                .map(|i| {
                    let (a, b) = (order[i], order[(i + 1) % order.len()]);
                    weights[a][b] + weights[b][a]
                })
                .sum();
        }
        let mut best = i64::MIN;
        for i in depth..order.len() {
            order.swap(depth, i);
            best = best.max(search(weights, order, depth + 1));
            order.swap(depth, i);
        }
        best
    }
    search(weights, &mut (0..weights.len()).collect::<Vec<_>>(), 1)
}

fn solve(source: &str, include_self: bool) -> i64 {
    let mut edges = HashMap::new();
    let mut guests = BTreeSet::new();
    for line in source
        .lines()
        .map(str::trim)
        .filter(|line| !line.is_empty())
    {
        let words: Vec<_> = line.split_whitespace().collect();
        assert!(
            words.len() == 11
                && words[1] == "would"
                && words[4..10] == ["happiness", "units", "by", "sitting", "next", "to"],
            "Invalid happiness statement"
        );
        let a = words[0];
        let b = words[10].strip_suffix('.').expect("Missing full stop");
        assert!(
            !a.is_empty()
                && !b.is_empty()
                && a != b
                && a.bytes().chain(b.bytes()).all(|c| c.is_ascii_alphabetic())
        );
        assert!(words[3].bytes().all(|c| c.is_ascii_digit()));
        let amount: i64 = words[3].parse().expect("Invalid happiness amount");
        let amount = match words[2] {
            "gain" => amount,
            "lose" => -amount,
            _ => panic!("Invalid happiness sign"),
        };
        assert!(
            edges.insert((a, b), amount).is_none(),
            "Duplicate statement"
        );
        guests.insert(a);
        guests.insert(b);
    }
    let names: Vec<_> = guests.into_iter().collect();
    assert!(names.len() >= 2, "Expected at least two guests");
    let count = names.len() + usize::from(include_self);
    let mut weights = vec![vec![0; count]; count];
    for (a, from) in names.iter().enumerate() {
        for (b, to) in names.iter().enumerate() {
            if a != b {
                weights[a][b] = *edges
                    .get(&(*from, *to))
                    .expect("Missing happiness statement");
            }
        }
    }
    maximum(&weights)
}

const SAMPLE: &str = "Alice would gain 54 happiness units by sitting next to Bob.
Alice would lose 79 happiness units by sitting next to Carol.
Alice would lose 2 happiness units by sitting next to David.
Bob would gain 83 happiness units by sitting next to Alice.
Bob would lose 7 happiness units by sitting next to Carol.
Bob would lose 63 happiness units by sitting next to David.
Carol would lose 62 happiness units by sitting next to Alice.
Carol would gain 60 happiness units by sitting next to Bob.
Carol would gain 55 happiness units by sitting next to David.
David would gain 46 happiness units by sitting next to Alice.
David would lose 7 happiness units by sitting next to Bob.
David would gain 41 happiness units by sitting next to Carol.";

fn main() {
    assert_eq!(solve(SAMPLE, false), 330);
    assert_eq!(solve(SAMPLE, true), 286);
    assert_eq!(
        maximum(&[vec![0, -1, -1], vec![-1, 0, -1], vec![-1, -1, 0]]),
        -6
    );
    let input = fs::read_to_string("../input.txt").expect("Cannot read input");
    println!("Rust: {}", solve(&input, false));
}
