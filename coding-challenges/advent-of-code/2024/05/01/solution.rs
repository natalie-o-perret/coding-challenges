fn number(s: &str) -> i128 {
    s.trim().parse::<i64>().expect("invalid integer") as i128
}
fn solve(source: &str, part2: bool) -> i128 {
    let s = source.replace('\r', "");
    let (rules, updates) = s
        .trim()
        .split_once("\n\n")
        .expect("expected rules and updates");
    let edges: Vec<(i128, i128)> = rules
        .lines()
        .map(|l| {
            let (a, b) = l.split_once('|').expect("invalid rule");
            (number(a), number(b))
        })
        .collect();
    let mut total = 0i128;
    for line in updates.lines() {
        let row: Vec<_> = line.split(',').map(number).collect();
        assert!(
            row.len() % 2 == 1
                && row.iter().collect::<std::collections::HashSet<_>>().len() == row.len(),
            "invalid update"
        );
        let valid = edges.iter().all(|(a, b)| {
            match (
                row.iter().position(|v| v == a),
                row.iter().position(|v| v == b),
            ) {
                (Some(i), Some(j)) => i < j,
                _ => true,
            }
        });
        if valid && !part2 {
            total = total.checked_add(row[row.len() / 2]).unwrap();
        }
        if !valid && part2 {
            let mut pending = row.clone();
            let mut ordered = Vec::new();
            while !pending.is_empty() {
                let i = pending
                    .iter()
                    .position(|v| !edges.iter().any(|(a, b)| b == v && pending.contains(a)))
                    .expect("cyclic induced rules");
                ordered.push(pending.remove(i));
            }
            total = total.checked_add(ordered[row.len() / 2]).unwrap();
        }
    }
    total
}

fn main() {
    assert_eq!(solve("1|2\n2|3\n\n1,2,3\n3,1,2\n2,3,1\n", false), 2);
    assert_eq!(solve("1|2\n2|3\n\n1,2,3\n3,1,2\n2,3,1\n", true), 4);
    let s = std::fs::read_to_string("../input.txt").expect("read input");
    println!("Rust: {}", solve(&s, false));
}
