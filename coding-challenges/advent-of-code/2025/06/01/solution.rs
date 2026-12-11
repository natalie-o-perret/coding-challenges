use std::fs;

fn solve(source: &str) -> u128 {
    let text = source.replace("\r\n", "\n");
    let rows: Vec<_> = text.trim_end_matches('\n').split('\n').collect();
    assert!(rows.len() >= 2, "empty worksheet");
    let (ops, data) = rows.split_last().unwrap();
    assert!(
        data.iter()
            .all(|r| r.bytes().all(|c| c == b' ' || c.is_ascii_digit()))
            && ops.bytes().all(|c| b" +*".contains(&c)),
        "invalid worksheet"
    );
    let operators: Vec<_> = ops.split_whitespace().collect();
    assert!(
        !operators.is_empty() && operators.iter().all(|op| *op == "+" || *op == "*"),
        "invalid operators"
    );
    let numbers: Vec<Vec<u128>> = data
        .iter()
        .map(|r| {
            r.split_whitespace()
                .map(|s| s.parse().expect("number exceeds u128"))
                .collect()
        })
        .collect();
    assert!(
        numbers.iter().all(|r| r.len() == operators.len()),
        "ragged worksheet"
    );
    let mut total = 0u128;
    for (col, op) in operators.iter().enumerate() {
        let mut value = if *op == "+" { 0u128 } else { 1u128 };
        for row in &numbers {
            value = if *op == "+" {
                value.checked_add(row[col])
            } else {
                value.checked_mul(row[col])
            }
            .expect("arithmetic exceeds u128");
        }
        total = total.checked_add(value).expect("total exceeds u128");
    }
    total
}

fn main() {
    assert_eq!(solve(" 12   3\n  4  25\n +   * \n"), 91);
    assert_eq!(solve("1 0\n2 3\n+ *\n"), 3);
    println!(
        "Rust: {}",
        solve(&fs::read_to_string("../input.txt").unwrap())
    );
}
