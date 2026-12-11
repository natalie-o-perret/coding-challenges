use std::collections::{HashMap, HashSet};

fn paths<'a>(
    node: &'a str,
    seen: u8,
    required: bool,
    graph: &HashMap<&'a str, Vec<&'a str>>,
    memo: &mut HashMap<(&'a str, u8), u128>,
    visiting: &mut HashSet<(&'a str, u8)>,
) -> u128 {
    let seen = seen
        | match node {
            "dac" => 1,
            "fft" => 2,
            _ => 0,
        };
    if node == "out" {
        return u128::from(!required || seen == 3);
    }
    let state = (node, seen);
    if let Some(&answer) = memo.get(&state) {
        return answer;
    }
    assert!(visiting.insert(state), "cyclic device graph");
    let mut total = 0u128;
    for &child in graph.get(node).into_iter().flatten() {
        total = total
            .checked_add(paths(child, seen, required, graph, memo, visiting))
            .expect("path count exceeds u128");
    }
    visiting.remove(&state);
    memo.insert(state, total);
    total
}

fn solve(source: &str, required: bool) -> u128 {
    let mut graph = HashMap::new();
    for line in source.lines().filter(|line| !line.trim().is_empty()) {
        let (node, outputs) = line.split_once(':').expect("invalid device");
        let valid = |s: &str| !s.is_empty() && s.bytes().all(|c| c.is_ascii_lowercase());
        assert!(valid(node), "invalid device name");
        let children: Vec<_> = outputs.split_whitespace().collect();
        assert!(children.iter().all(|name| valid(name)), "invalid output");
        assert!(graph.insert(node, children).is_none(), "duplicate device");
    }
    paths(
        if required { "svr" } else { "you" },
        0,
        required,
        &graph,
        &mut HashMap::new(),
        &mut HashSet::new(),
    )
}

fn main() {
    assert_eq!(solve("you: a b\na: out\nb: out\n", false), 2);
    assert_eq!(solve("svr: dac\ndac: fft\nfft: out\n", true), 1);
    assert_eq!(solve("svr: fft\nfft: dac\ndac: out\n", true), 1);
    assert_eq!(solve("svr: fft\nfft: out\n", true), 0);
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap(), false)
    );
}
