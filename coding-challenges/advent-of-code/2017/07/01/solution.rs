type Nodes = std::collections::HashMap<String, (i64, Vec<String>)>;
fn total(
    name: &str,
    nodes: &Nodes,
    totals: &mut std::collections::HashMap<String, i64>,
    visiting: &mut std::collections::HashSet<String>,
) -> i64 {
    assert!(visiting.insert(name.to_owned()), "cycle");
    let (weight, children) = &nodes[name];
    let sum = weight
        + children
            .iter()
            .map(|c| total(c, nodes, totals, visiting))
            .sum::<i64>();
    visiting.remove(name);
    totals.insert(name.to_owned(), sum);
    sum
}
fn balanced(name: &str, changed: &str, delta: i64, nodes: &Nodes) -> Option<i64> {
    let (weight, children) = &nodes[name];
    let sub: Vec<i64> = children
        .iter()
        .map(|c| balanced(c, changed, delta, nodes))
        .collect::<Option<_>>()?;
    if sub.windows(2).any(|w| w[0] != w[1]) {
        None
    } else {
        Some(weight + if name == changed { delta } else { 0 } + sub.iter().sum::<i64>())
    }
}
fn solve(source: &str, part: u8) -> String {
    let mut nodes = Nodes::new();
    for line in source.lines() {
        let clean = line.replace(['(', ')', ','], "");
        let f: Vec<_> = clean.split_whitespace().collect();
        assert!(f.len() >= 2 && (f.len() == 2 || f[2] == "->"));
        let children = if f.len() > 2 {
            f[3..].iter().map(|s| s.to_string()).collect()
        } else {
            vec![]
        };
        assert!(nodes
            .insert(f[0].to_owned(), (f[1].parse().unwrap(), children))
            .is_none());
    }
    let mut parents = std::collections::HashMap::new();
    for (name, (_, children)) in &nodes {
        for c in children {
            assert!(nodes.contains_key(c));
            assert!(parents.insert(c.clone(), name.clone()).is_none());
        }
    }
    let roots: Vec<_> = nodes
        .keys()
        .filter(|n| !parents.contains_key(*n))
        .cloned()
        .collect();
    assert_eq!(roots.len(), 1);
    let root = &roots[0];
    let mut totals = std::collections::HashMap::new();
    total(
        root,
        &nodes,
        &mut totals,
        &mut std::collections::HashSet::new(),
    );
    assert_eq!(totals.len(), nodes.len());
    if part == 1 {
        return root.clone();
    }
    let mut answers = vec![];
    for (name, (weight, _)) in &nodes {
        let mut branch = name;
        while let Some(parent) = parents.get(branch) {
            if let Some(sibling) = nodes[parent].1.iter().find(|c| *c != branch) {
                let delta = totals[sibling] - totals[branch];
                if delta != 0 && balanced(root, name, delta, &nodes).is_some() {
                    answers.push(weight + delta);
                }
                break;
            }
            branch = parent;
        }
    }
    assert_eq!(answers.len(), 1, "ambiguous or balanced tower");
    answers[0].to_string()
}
fn main() {
    assert_eq!(
        solve(
            "root (1) -> left, right\nleft (1) -> a, b, c\na (2)\nb (2)\nc (3)\nright (7)",
            1
        ),
        "root"
    );
    assert_eq!(solve("pbga (66)\nxhth (57)\nebii (61)\nhavc (66)\nktlj (57)\nfwft (72) -> ktlj, cntj, xhth\nqoyq (66)\npadx (45) -> pbga, havc, qoyq\ntknk (41) -> ugml, padx, fwft\njptl (61)\nugml (68) -> gyxo, ebii, jptl\ngyxo (61)\ncntj (57)",1),"tknk");
    let input = std::fs::read_to_string("../input.txt").unwrap();
    println!("Rust: {}", solve(&input, 1));
}
