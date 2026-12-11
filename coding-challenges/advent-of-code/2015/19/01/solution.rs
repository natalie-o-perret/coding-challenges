use std::collections::HashSet;
use std::fs;

fn molecule(text: &str) -> &str {
    assert!(
        !text.is_empty() && text.bytes().all(|c| c.is_ascii_alphanumeric()),
        "Invalid molecule"
    );
    text
}

fn solve(text: &str) -> usize {
    let text = text.trim().replace("\r\n", "\n");
    let sections: Vec<_> = text.split("\n\n").collect();
    assert_eq!(
        sections.len(),
        2,
        "Expected rules, a blank line, and one molecule"
    );
    let target = molecule(sections[1]);
    let mut results = HashSet::new();
    for line in sections[0].split('\n') {
        let sides: Vec<_> = line.split(" => ").collect();
        assert_eq!(sides.len(), 2, "Invalid replacement rule");
        let (left, right) = (molecule(sides[0]), molecule(sides[1]));
        for i in 0..target.len() {
            if target[i..].starts_with(left) {
                results.insert(format!(
                    "{}{}{}",
                    &target[..i],
                    right,
                    &target[i + left.len()..]
                ));
            }
        }
    }
    results.len()
}

fn main() {
    let sample = "H => HO\nH => OH\nO => HH\ne => H\ne => O\n\n";
    assert_eq!(solve(&(sample.to_owned() + "HOH")), 4);
    assert_eq!(solve(&(sample.to_owned() + "HOHOHO")), 7);
    assert_eq!(solve("H => OO\n\nH2O"), 1);
    assert_eq!(solve("e => He\nH => HO\n\nHOe"), 2);
    assert_eq!(solve("H => O\n\nHeH"), 2);
    assert_eq!(solve("AA => B\n\nAAA"), 2);
    assert_eq!(solve("H => H\nH => H\n\nHH"), 1);
    println!(
        "Rust: {}",
        solve(&fs::read_to_string("../input.txt").expect("Cannot read input"))
    );
}
