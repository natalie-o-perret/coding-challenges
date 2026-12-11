fn solve(source: &str, part: u8) -> String {
    source
        .lines()
        .filter(|line| {
            let words: Vec<String> = line
                .split_whitespace()
                .map(|w| {
                    if part == 1 {
                        w.to_owned()
                    } else {
                        let mut chars: Vec<char> = w.chars().collect();
                        chars.sort_unstable();
                        chars.into_iter().collect()
                    }
                })
                .collect();
            let unique: std::collections::HashSet<_> = words.iter().collect();
            words.len() == unique.len()
        })
        .count()
        .to_string()
}
fn main() {
    assert_eq!(solve("abc bca\nfoo bar\nx x\nabc cab bca", 1), "3");
    assert_eq!(
        solve(
            "aa bb cc dd ee\naa bb cc dd aa\naa bb cc dd aaa\nabc bca",
            1
        ),
        "3"
    );
    let input = std::fs::read_to_string("../input.txt").unwrap();
    println!("Rust: {}", solve(&input, 1));
}
