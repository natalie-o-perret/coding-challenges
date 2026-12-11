use std::cmp::Reverse;
use std::collections::{BinaryHeap, HashMap, VecDeque};
use std::fs;

type Rule = (Vec<String>, Vec<String>);

fn atoms(text: &str) -> Vec<String> {
    let bytes = text.as_bytes();
    let mut tokens = Vec::new();
    let mut i = 0;
    while i < bytes.len() {
        if bytes[i] == b'e' {
            tokens.push("e".to_owned());
            i += 1;
            continue;
        }
        if !bytes[i].is_ascii_uppercase() {
            return Vec::new();
        }
        let start = i;
        i += 1;
        if i < bytes.len() && bytes[i].is_ascii_lowercase() {
            i += 1;
        }
        tokens.push(text[start..i].to_owned());
    }
    tokens
}

fn valid(text: &str) -> bool {
    !text.is_empty() && text.bytes().all(|c| c.is_ascii_alphanumeric())
}

fn parse(text: &str) -> (Vec<(String, String)>, String) {
    let text = text.trim().replace("\r\n", "\n");
    let sections: Vec<_> = text.split("\n\n").collect();
    assert!(
        sections.len() == 2 && valid(sections[1]),
        "Expected rules, a blank line, and one molecule"
    );
    let rules = sections[0]
        .split('\n')
        .map(|line| {
            let sides: Vec<_> = line.split(" => ").collect();
            assert_eq!(sides.len(), 2, "Invalid replacement rule");
            assert!(
                valid(sides[0]) && valid(sides[1]),
                "Invalid replacement rule"
            );
            (sides[0].to_owned(), sides[1].to_owned())
        })
        .collect();
    (rules, sections[1].to_owned())
}

fn replacements(word: &[String], left: &[String], right: &[String]) -> Vec<Vec<String>> {
    let mut results = Vec::new();
    for i in 0..word.len() {
        if i + left.len() <= word.len() && word[i..i + left.len()] == *left {
            let mut next = word[..i].to_vec();
            next.extend_from_slice(right);
            next.extend_from_slice(&word[i + left.len()..]);
            results.push(next);
        }
    }
    results
}

fn reverse_search(rules: &[(String, String)], target: &str) -> Option<usize> {
    assert!(
        rules.iter().all(|(a, b)| b.len() >= a.len()),
        "Raw-string search requires nonshrinking rules"
    );
    let shrink = rules
        .iter()
        .map(|(a, b)| b.len() - a.len())
        .max()
        .unwrap_or(1)
        .max(1);
    let heuristic = |word: &str| (word.len() - 1 + shrink - 1) / shrink;
    let mut queue = BinaryHeap::new();
    queue.push(Reverse((heuristic(target), 0, target.to_owned())));
    let mut best = HashMap::new();
    best.insert(target.to_owned(), 0);
    while let Some(Reverse((_, cost, word))) = queue.pop() {
        if best[&word] != cost {
            continue;
        }
        if word == "e" {
            return Some(cost);
        }
        for (left, right) in rules {
            for i in 0..word.len() {
                if !word[i..].starts_with(right) {
                    continue;
                }
                let next = format!("{}{}{}", &word[..i], left, &word[i + right.len()..]);
                if cost + 1 < *best.get(&next).unwrap_or(&usize::MAX) {
                    best.insert(next.clone(), cost + 1);
                    queue.push(Reverse((cost + 1 + heuristic(&next), cost + 1, next)));
                }
            }
        }
    }
    None
}

fn relax(costs: &mut HashMap<usize, usize>, symbol: usize, cost: usize) {
    let old = costs.entry(symbol).or_insert(cost);
    *old = (*old).min(cost);
}

fn chart_minimum(rules: &[Rule], target: &[String]) -> Option<usize> {
    let mut ids = HashMap::new();
    ids.insert("e".to_owned(), 0);
    for symbol in target
        .iter()
        .chain(rules.iter().flat_map(|(a, b)| a.iter().chain(b)))
    {
        let next = ids.len();
        ids.entry(symbol.clone()).or_insert(next);
    }
    let mut size = ids.len();
    let mut units: HashMap<usize, Vec<usize>> = HashMap::new();
    let mut binary: HashMap<usize, Vec<(usize, usize, usize)>> = HashMap::new();
    for (left, right) in rules {
        let mut parent = ids[&left[0]];
        let children: Vec<_> = right.iter().map(|s| ids[s]).collect();
        if children.len() == 1 {
            units.entry(children[0]).or_default().push(parent);
        } else {
            for i in 0..children.len() - 2 {
                binary
                    .entry(children[i])
                    .or_default()
                    .push((parent, size, usize::from(i == 0)));
                parent = size;
                size += 1;
            }
            binary
                .entry(children[children.len() - 2])
                .or_default()
                .push((
                    parent,
                    children[children.len() - 1],
                    usize::from(children.len() == 2),
                ));
        }
    }
    // Unit closure handles cycles. Only one binarised edge costs a rewrite.
    let ancestors: Vec<_> = (0..size)
        .map(|child| {
            let mut costs = HashMap::new();
            costs.insert(child, 0);
            let mut queue = VecDeque::new();
            queue.push_back(child);
            while let Some(current) = queue.pop_front() {
                for &parent in units.get(&current).into_iter().flatten() {
                    if !costs.contains_key(&parent) {
                        costs.insert(parent, costs[&current] + 1);
                        queue.push_back(parent);
                    }
                }
            }
            costs
        })
        .collect();
    let n = target.len();
    let mut chart = vec![vec![HashMap::new(); n + 1]; n];
    for length in 1..=n {
        for start in 0..=n - length {
            let end = start + length;
            let mut cell = HashMap::new();
            if length == 1 {
                cell.insert(ids[&target[start]], 0);
            }
            for split in start + 1..end {
                for (&child, &cost) in &chart[start][split] {
                    for &(parent, sibling, weight) in binary.get(&child).into_iter().flatten() {
                        if let Some(other) = chart[split][end].get(&sibling) {
                            relax(&mut cell, parent, cost + other + weight);
                        }
                    }
                }
            }
            for (child, cost) in cell.clone() {
                for (&parent, &weight) in &ancestors[child] {
                    relax(&mut cell, parent, cost + weight);
                }
            }
            chart[start][end] = cell;
        }
    }
    chart[0][n].get(&ids["e"]).copied()
}

fn solve(text: &str) -> usize {
    let (rules, target) = parse(text);
    let token_target = atoms(&target);
    let token_rules: Vec<_> = rules.iter().map(|(a, b)| (atoms(a), atoms(b))).collect();
    let symbols: Vec<_> = token_target
        .iter()
        .chain(token_rules.iter().flat_map(|(_, b)| b))
        .collect();
    // A two-letter LHS can also straddle X + e.
    let crosses = rules.iter().any(|(a, _)| {
        a.len() == 2
            && a.ends_with('e')
            && symbols.iter().any(|s| s.as_str() == &a[..1])
            && symbols.iter().any(|s| s.as_str() == "e")
    });
    let safe = !crosses
        && !token_target.is_empty()
        && token_rules
            .iter()
            .all(|(a, b)| a.len() == 1 && !b.is_empty())
        && rules.iter().all(|(a, _)| {
            symbols
                .iter()
                .all(|atom| !atom.contains(a.as_str()) || **atom == *a)
        });
    let answer = if safe {
        chart_minimum(&token_rules, &token_target)
    } else {
        reverse_search(&rules, &target)
    };
    answer.expect("Molecule cannot be derived from e")
}

fn main() {
    let sample = "H => HO\nH => OH\nO => HH\ne => H\ne => O\n\n";
    assert_eq!(solve(&(sample.to_owned() + "HOH")), 3);
    assert_eq!(solve(&(sample.to_owned() + "HOHOHO")), 6);
    assert_eq!(solve("e => AB\nAB => ABA\n\nABA"), 2);
    assert_eq!(solve("e => ABCD\n\nABCD"), 1);
    assert_eq!(solve("e => He\nH => HO\n\nHOe"), 2);
    assert_eq!(solve("e => H2O\nH => OO\n\nOO2O"), 2);
    assert_eq!(solve("e => BH\nB => H\nH => e\nHe => ZZ\n\nZZ"), 4);
    let choices: Vec<_> = [
        ("e", "A"),
        ("e", "B"),
        ("A", "AA"),
        ("A", "B"),
        ("B", "AB"),
        ("B", "A"),
    ]
    .iter()
    .map(|(a, b)| (atoms(a), atoms(b)))
    .collect();
    // Every subset, including unit cycles and unreachable words, checked against BFS.
    for mask in 0..64 {
        let rules: Vec<_> = choices
            .iter()
            .enumerate()
            .filter(|(i, _)| mask & (1 << i) != 0)
            .map(|(_, r)| r.clone())
            .collect();
        let mut distances = HashMap::new();
        distances.insert(atoms("e"), 0);
        let mut queue = VecDeque::new();
        queue.push_back(atoms("e"));
        while let Some(word) = queue.pop_front() {
            for (left, right) in &rules {
                for next in replacements(&word, left, right) {
                    if next.len() <= 3 && !distances.contains_key(&next) {
                        distances.insert(next.clone(), distances[&word] + 1);
                        queue.push_back(next);
                    }
                }
            }
        }
        for length in 1..=3 {
            for bits in 0..1 << length {
                let word: Vec<_> = (0..length)
                    .map(|i| if bits & (1 << i) == 0 { "A" } else { "B" }.to_owned())
                    .collect();
                assert_eq!(chart_minimum(&rules, &word), distances.get(&word).copied());
            }
        }
    }
    println!(
        "Rust: {}",
        solve(&fs::read_to_string("../input.txt").expect("Cannot read input"))
    );
}
