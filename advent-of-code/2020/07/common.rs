use std::collections::{HashMap, HashSet};
type Rules = HashMap<String, Vec<(String, i64)>>;
fn colour(s: &str) -> bool {
    let words: Vec<_> = s.split(' ').collect();
    words.len() == 2
        && words
            .iter()
            .all(|w| !w.is_empty() && w.bytes().all(|c| c.is_ascii_lowercase()))
}
fn visit(
    c: &str,
    rules: &Rules,
    part: usize,
    memo: &mut HashMap<String, i64>,
    active: &mut HashSet<String>,
) -> i64 {
    if let Some(&v) = memo.get(c) {
        return v;
    }
    assert!(active.insert(c.to_string()), "cyclic rules");
    let mut result = 0i64;
    for (child, n) in rules.get(c).expect("undefined colour") {
        let v = visit(child, rules, part, memo, active);
        if part == 2 {
            result = result
                .checked_add(n.checked_mul(1i64.checked_add(v).unwrap()).unwrap())
                .unwrap();
        } else if child == "shiny gold" || v != 0 {
            result = 1;
        }
    }
    active.remove(c);
    memo.insert(c.to_string(), result);
    result
}
pub fn solve(text: &str, part: usize) -> i64 {
    let mut rules = Rules::new();
    for line in text.lines() {
        let (outer, contents) = line
            .strip_suffix('.')
            .expect("missing period")
            .split_once(" bags contain ")
            .expect("invalid rule");
        assert!(colour(outer));
        let mut children = Vec::new();
        if contents != "no other bags" {
            for item in contents.split(", ") {
                let (n, name) = item.split_once(' ').expect("missing count");
                assert!(!n.is_empty() && n.bytes().all(|c| c.is_ascii_digit()));
                let n: i64 = n.parse().unwrap();
                let name = name
                    .strip_suffix(" bags")
                    .or_else(|| name.strip_suffix(" bag"))
                    .expect("invalid bag suffix");
                assert!(n > 0 && colour(name));
                children.push((name.to_string(), n));
            }
        }
        assert!(
            rules.insert(outer.to_string(), children).is_none(),
            "duplicate rule"
        );
    }
    assert!(rules.contains_key("shiny gold"));
    let mut memo = HashMap::new();
    for c in rules.keys() {
        visit(c, &rules, part, &mut memo, &mut HashSet::new());
    }
    if part == 2 {
        memo["shiny gold"]
    } else {
        memo.iter()
            .filter(|(k, _)| k.as_str() != "shiny gold")
            .map(|(_, v)| v)
            .sum()
    }
}
