fn solve(source: &str, part: u8) -> String {
    let mut registers = std::collections::HashMap::new();
    let mut highest = 0_i64;
    for line in source.lines() {
        let f: Vec<_> = line.split_whitespace().collect();
        assert!(f.len() == 7 && f[3] == "if" && (f[1] == "inc" || f[1] == "dec"));
        let amount: i64 = f[2].parse().unwrap();
        let value: i64 = f[6].parse().unwrap();
        registers.entry(f[0]).or_insert(0);
        let a = *registers.entry(f[4]).or_insert(0);
        let yes = match f[5] {
            ">" => a > value,
            "<" => a < value,
            ">=" => a >= value,
            "<=" => a <= value,
            "==" => a == value,
            "!=" => a != value,
            _ => panic!("invalid comparison"),
        };
        if yes {
            let v = registers.get_mut(f[0]).unwrap();
            *v += if f[1] == "inc" { amount } else { -amount };
            highest = highest.max(*v);
        }
    }
    (if part == 1 {
        registers.values().copied().max().unwrap_or(0)
    } else {
        highest
    })
    .to_string()
}
fn main() {
    assert_eq!(solve("a dec 1 if b == 0", 1), "0");
    assert_eq!(solve("a inc 5 if a == 0\na dec 10 if a == 5", 1), "-5");
    assert_eq!(
        solve(
            "b inc 5 if a > 1\na inc 1 if b < 5\nc dec -10 if a >= 1\nc inc -20 if c == 10",
            1
        ),
        "1"
    );
    let input = std::fs::read_to_string("../input.txt").unwrap();
    println!("Rust: {}", solve(&input, 1));
}
