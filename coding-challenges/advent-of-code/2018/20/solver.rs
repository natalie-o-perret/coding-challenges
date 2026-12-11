use std::collections::{HashMap, HashSet, VecDeque};
pub fn solve(source: &str, threshold: usize) -> (usize, usize) {
    let text = source.trim();
    assert!(text.starts_with('^') && text.ends_with('$'));
    let mut graph: HashMap<(i32, i32), HashSet<(i32, i32)>> = HashMap::new();
    let mut current = HashSet::from([(0, 0)]);
    let mut stack: Vec<(HashSet<(i32, i32)>, HashSet<(i32, i32)>)> = Vec::new();
    for c in text[1..text.len() - 1].chars() {
        match c {
            'N' | 'E' | 'S' | 'W' => {
                let (dx, dy) = match c {
                    'N' => (0, -1),
                    'S' => (0, 1),
                    'E' => (1, 0),
                    _ => (-1, 0),
                };
                let mut next = HashSet::new();
                for &(x, y) in &current {
                    let q = (x + dx, y + dy);
                    graph.entry((x, y)).or_default().insert(q);
                    graph.entry(q).or_default().insert((x, y));
                    next.insert(q);
                }
                current = next;
            }
            '(' => stack.push((current.clone(), HashSet::new())),
            '|' => {
                let (start, ends) = stack.last_mut().expect("Unexpected alternative");
                ends.extend(current);
                current = start.clone();
            }
            ')' => {
                let (_, ends) = stack.pop().expect("Unexpected close");
                current.extend(ends);
            }
            _ => panic!("Invalid expression"),
        }
    }
    assert!(stack.is_empty());
    let mut distances = HashMap::from([((0, 0), 0)]);
    let mut queue = VecDeque::from([(0, 0)]);
    while let Some(p) = queue.pop_front() {
        if let Some(neighbours) = graph.get(&p) {
            for &q in neighbours {
                if !distances.contains_key(&q) {
                    distances.insert(q, distances[&p] + 1);
                    queue.push_back(q);
                }
            }
        }
    }
    (
        *distances.values().max().unwrap(),
        distances.values().filter(|&&d| d >= threshold).count(),
    )
}
pub fn check() {
    assert_eq!(solve("^(E|NNNN)SSSS$", 1000), (5, 0));
    assert_eq!(solve(&format!("^{}$", "E".repeat(1001)), 1000), (1001, 2));
    assert_eq!(solve("^WNE$", 1000).0, 3);
    assert_eq!(solve("^ENWWW(NEEE|SSE(EE|N))$", 1000).0, 10);
    assert_eq!(solve("^N(E|W)N$", 2), (3, 4));
    assert_eq!(solve("^N(E|)N$", 1000).0, 3);
}
