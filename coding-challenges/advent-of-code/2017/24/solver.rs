fn visit(components: &[(u64, u64)], used: &mut [bool], port: u64) -> (u64, (usize, u64)) {
    let (mut strongest, mut longest) = (0, (0, 0));
    for (i, &(a, b)) in components.iter().enumerate() {
        if used[i] || (a != port && b != port) {
            continue;
        }
        used[i] = true;
        let (strength, (length, long_strength)) =
            visit(components, used, if a == port { b } else { a });
        used[i] = false;
        strongest = strongest.max(a + b + strength);
        longest = longest.max((length + 1, a + b + long_strength));
    }
    (strongest, longest)
}
pub fn bridges(source: &str) -> (u64, u64) {
    let components: Vec<_> = source
        .lines()
        .filter(|s| !s.trim().is_empty())
        .map(|line| {
            let (a, b) = line.trim().split_once('/').expect("Invalid component");
            (a.parse().unwrap(), b.parse().unwrap())
        })
        .collect();
    let (strongest, (_, longest)) = visit(&components, &mut vec![false; components.len()], 0);
    (strongest, longest)
}
