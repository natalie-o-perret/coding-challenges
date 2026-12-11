fn possible(target: u128, ns: &[u128], concat: bool) -> bool {
    if ns.len() == 1 {
        return target == ns[0];
    }
    let n = ns[ns.len() - 1];
    let rest = &ns[..ns.len() - 1];
    if target >= n && possible(target - n, rest, concat) {
        return true;
    }
    if n == 0 {
        if target == 0 {
            return true;
        }
    } else if target % n == 0 && possible(target / n, rest, concat) {
        return true;
    }
    let scale = 10u128.pow(n.to_string().len() as u32);
    concat && target % scale == n && possible(target / scale, rest, concat)
}
fn solve(source: &str, part2: bool) -> i128 {
    let mut total = 0i128;
    for line in source.lines().filter(|l| !l.trim().is_empty()) {
        let (t, values) = line.split_once(':').expect("invalid equation");
        let target = t.trim().parse::<u64>().expect("invalid target") as u128;
        let ns: Vec<_> = values
            .split_whitespace()
            .map(|s| s.parse::<u64>().expect("invalid operand") as u128)
            .collect();
        assert!(!ns.is_empty(), "empty equation");
        if possible(target, &ns, part2) {
            total = total.checked_add(target as i128).unwrap();
        }
    }
    total
}

fn main() {
    assert_eq!(
        solve("10: 5 5\n15: 1 5\n20: 2 3 4\n123: 1 2 3\n7: 9 9\n", false),
        30
    );
    assert_eq!(
        solve("10: 5 5\n15: 1 5\n20: 2 3 4\n123: 1 2 3\n7: 9 9\n", true),
        168
    );
    let s = std::fs::read_to_string("../input.txt").expect("read input");
    println!("Rust: {}", solve(&s, false));
}
