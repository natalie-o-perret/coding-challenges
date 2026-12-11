fn solve(source: &str, part: u8) -> String {
    let mut banks: Vec<i64> = source
        .split_whitespace()
        .map(|s| s.parse().unwrap())
        .collect();
    assert!(!banks.is_empty() && banks.iter().all(|v| *v >= 0));
    let mut seen = std::collections::HashMap::new();
    let mut steps = 0;
    loop {
        if let Some(first) = seen.insert(banks.clone(), steps) {
            return (if part == 1 { steps } else { steps - first }).to_string();
        }
        let mut index = 0;
        for i in 1..banks.len() {
            if banks[i] > banks[index] {
                index = i;
            }
        }
        let blocks = banks[index];
        banks[index] = 0;
        let length = banks.len();
        for v in &mut banks {
            *v += blocks / length as i64;
        }
        for k in 1..=blocks % length as i64 {
            banks[(index + k as usize) % length] += 1;
        }
        steps += 1;
    }
}
fn main() {
    assert_eq!(solve("0", 2), "1");
    assert_eq!(solve("1 1", 2), "2");
    assert_eq!(solve("0 2 7 0", 2), "4");
    let input = std::fs::read_to_string("../input.txt").unwrap();
    println!("Rust: {}", solve(&input, 2));
}
