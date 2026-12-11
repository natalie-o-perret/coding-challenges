fn solve(source: &str, part: u8) -> String {
    let mut jumps: Vec<i64> = source
        .split_whitespace()
        .map(|s| s.parse().unwrap())
        .collect();
    let (mut position, mut steps) = (0_i64, 0_u64);
    while position >= 0 && (position as usize) < jumps.len() {
        let i = position as usize;
        let offset = jumps[i];
        jumps[i] += if part == 2 && offset >= 3 { -1 } else { 1 };
        position += offset;
        steps += 1;
    }
    steps.to_string()
}
fn main() {
    assert_eq!(solve("-1", 2), "1");
    assert_eq!(solve("0\n3\n0\n1\n-3", 2), "10");
    let input = std::fs::read_to_string("../input.txt").unwrap();
    println!("Rust: {}", solve(&input, 2));
}
