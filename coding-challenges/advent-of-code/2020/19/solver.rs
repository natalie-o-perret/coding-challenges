use std::collections::{BTreeMap, BTreeSet};
#[derive(Clone)]
enum Rule {
    Terminal(u8),
    Branches(Vec<Vec<usize>>),
}
pub fn solve(source: &str, part: u8) -> String {
    let normalized = source.replace("\r\n", "\n");
    let (definitions, messages) = normalized
        .trim()
        .split_once("\n\n")
        .expect("Expected rules and messages");
    let mut rules = BTreeMap::new();
    for line in definitions.lines() {
        let (key, body) = line.split_once(": ").expect("Invalid rule");
        assert!(key.bytes().all(|c| c.is_ascii_digit()));
        let key: usize = key.parse().unwrap();
        let rule = if body == "\"a\"" || body == "\"b\"" {
            Rule::Terminal(body.as_bytes()[1])
        } else {
            Rule::Branches(
                body.split(" | ")
                    .map(|branch| {
                        let values: Vec<usize> = branch
                            .split_whitespace()
                            .map(|n| {
                                assert!(n.bytes().all(|c| c.is_ascii_digit()));
                                n.parse().unwrap()
                            })
                            .collect();
                        assert!(!values.is_empty());
                        values
                    })
                    .collect(),
            )
        };
        assert!(rules.insert(key, rule).is_none(), "Duplicate rule");
    }
    assert!(rules.contains_key(&0));
    for rule in rules.values() {
        if let Rule::Branches(branches) = rule {
            for branch in branches {
                for n in branch {
                    assert!(rules.contains_key(n), "Undefined rule");
                }
            }
        }
    }
    if part == 2 {
        if rules.contains_key(&8) {
            assert!(rules.contains_key(&42));
            rules.insert(8, Rule::Branches(vec![vec![42], vec![42, 8]]));
        }
        if rules.contains_key(&11) {
            assert!(rules.contains_key(&42) && rules.contains_key(&31));
            rules.insert(11, Rule::Branches(vec![vec![42, 31], vec![42, 11, 31]]));
        }
    }
    let mut answer = 0;
    for message in messages.lines() {
        assert!(!message.is_empty() && message.bytes().all(|c| c == b'a' || c == b'b'));
        let n = message.len();
        let mut chart: BTreeMap<(usize, usize), BTreeSet<usize>> = rules
            .keys()
            .flat_map(|&r| (0..=n).map(move |s| ((r, s), BTreeSet::new())))
            .collect();
        loop {
            let mut changed = false;
            for (&key, rule) in &rules {
                for start in 0..n {
                    let mut ends = BTreeSet::new();
                    match rule {
                        Rule::Terminal(c) => {
                            if message.as_bytes()[start] == *c {
                                ends.insert(start + 1);
                            }
                        }
                        Rule::Branches(branches) => {
                            for branch in branches {
                                let mut positions = BTreeSet::from([start]);
                                for child in branch {
                                    positions = positions
                                        .iter()
                                        .flat_map(|&p| chart[&(*child, p)].iter().copied())
                                        .collect();
                                }
                                ends.extend(positions);
                            }
                        }
                    }
                    let cell = chart.get_mut(&(key, start)).unwrap();
                    let before = cell.len();
                    cell.extend(ends);
                    changed |= cell.len() != before;
                }
            }
            if !changed {
                break;
            }
        }
        answer += usize::from(chart[&(0, 0)].contains(&n));
    }
    answer.to_string()
}
pub fn check() {
    assert_eq!(solve("0: 1\n1: 1 2 | 2\n2: \"a\"\n\na\naa\naaa\nb", 1), "3");
    let text = "0: 8 11\n8: 42\n11: 42 31\n42: \"a\"\n31: \"b\"\n\naab\naaab\naaaabb\nab";
    assert_eq!(solve(text, 1), "1");
    assert_eq!(solve(text, 2), "3");
}
