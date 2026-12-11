use std::collections::{HashMap, HashSet};
fn ancestors<'a>(tree: &HashMap<&'a str, &'a str>, mut node: &'a str) -> Vec<&'a str> {
    let mut path = Vec::new();
    let mut seen = HashSet::from([node]);
    while let Some(&parent) = tree.get(node) {
        node = parent;
        assert!(seen.insert(node), "orbit cycle");
        path.push(node);
    }
    path
}
pub fn solve(text: &str, part: u8) -> i64 {
    let mut tree = HashMap::new();
    for line in text.split_whitespace() {
        let (a, b) = line.split_once(')').unwrap();
        assert!(!a.is_empty() && !b.is_empty() && !b.contains(')'));
        assert!(tree.insert(b, a).is_none(), "duplicate parent");
    }
    if part == 1 {
        return tree.keys().map(|n| ancestors(&tree, n).len() as i64).sum();
    }
    assert!(tree.contains_key("YOU") && tree.contains_key("SAN"));
    let a = ancestors(&tree, "YOU");
    let b = ancestors(&tree, "SAN");
    b.iter()
        .enumerate()
        .filter_map(|(j, n)| a.iter().position(|m| m == n).map(|i| (i + j) as i64))
        .min()
        .expect("disconnected orbits")
}
pub fn check() -> bool {
    let s = "COM)B B)C C)D D)E E)F B)G G)H D)I E)J J)K K)L";
    solve(s, 1) == 42 && solve(&format!("{s} K)YOU I)SAN"), 2) == 4
}
