use std::fs;

fn solve(source: &str) -> u128 {
    let text = source.replace("\r\n", "\n");
    let raw: Vec<_> = text.trim_end_matches('\n').split('\n').collect();
    assert!(raw.len() >= 2, "empty worksheet");
    assert!(
        raw[..raw.len() - 1]
            .iter()
            .all(|r| r.bytes().all(|c| c == b' ' || c.is_ascii_digit()))
            && raw.last().unwrap().bytes().all(|c| b" +*".contains(&c)),
        "invalid worksheet"
    );
    let width = raw.iter().map(|r| r.len()).max().unwrap();
    let rows: Vec<Vec<u8>> = raw
        .iter()
        .map(|r| {
            let mut v = r.as_bytes().to_vec();
            v.resize(width, b' ');
            v
        })
        .collect();
    let (mut total, mut problems) = (0u128, 0);
    let (mut values, mut ops) = (Vec::<u128>::new(), Vec::new());
    for col in 0..=width {
        if col == width || rows.iter().all(|r| r[col] == b' ') {
            if !values.is_empty() || !ops.is_empty() {
                assert!(
                    !values.is_empty() && ops.len() == 1,
                    "expected one operator per problem"
                );
                let mut value = if ops[0] == b'+' { 0u128 } else { 1u128 };
                for &n in &values {
                    value = if ops[0] == b'+' {
                        value.checked_add(n)
                    } else {
                        value.checked_mul(n)
                    }
                    .expect("arithmetic exceeds u128");
                }
                total = total.checked_add(value).expect("total exceeds u128");
                problems += 1;
                values.clear();
                ops.clear();
            }
        } else {
            let digits: String = rows[..rows.len() - 1]
                .iter()
                .map(|r| r[col] as char)
                .filter(|&c| c != ' ')
                .collect();
            if !digits.is_empty() {
                values.push(digits.parse().expect("number exceeds u128"));
            }
            let op = rows.last().unwrap()[col];
            if op != b' ' {
                ops.push(op);
            }
        }
    }
    assert!(problems > 0, "empty worksheet");
    total
}

fn main() {
    assert_eq!(solve(" 12   3\n  4  25\n +   * \n"), 95);
    assert_eq!(solve("1 0\n2 3\n+ *\n"), 15);
    println!(
        "Rust: {}",
        solve(&fs::read_to_string("../input.txt").unwrap())
    );
}
