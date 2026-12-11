fn solve(source: &str) -> u128 {
    let (mut twos, mut threes) = (0u128, 0u128);
    for identifier in source.split_whitespace() {
        let mut counts = [0usize; 26];
        for c in identifier.bytes() {
            assert!(c.is_ascii_lowercase(), "invalid ID");
            counts[(c - b'a') as usize] += 1;
        }
        twos += u128::from(counts.contains(&2));
        threes += u128::from(counts.contains(&3));
    }
    twos.checked_mul(threes).unwrap()
}

fn main() {
    assert_eq!(
        solve("abcdef bababc abbcde abcccd aabcdd abcdee ababab"),
        12
    );
    assert_eq!(solve("aaaa"), 0);
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap())
    );
}
