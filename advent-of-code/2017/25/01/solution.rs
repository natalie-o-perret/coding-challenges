use std::collections::{HashMap, HashSet};
fn field<'a>(line: &'a str, prefix: &str, suffix: &str) -> &'a str {
    line.strip_prefix(prefix)
        .unwrap()
        .strip_suffix(suffix)
        .unwrap()
}
fn checksum(source: &str) -> usize {
    let rows: Vec<_> = source
        .lines()
        .map(str::trim)
        .filter(|s| !s.is_empty())
        .collect();
    assert!(rows.len() >= 2 && (rows.len() - 2) % 9 == 0);
    let mut state = field(rows[0], "Begin in state ", ".");
    let steps: u64 = field(rows[1], "Perform a diagnostic checksum after ", " steps.")
        .parse()
        .unwrap();
    let mut rules = HashMap::new();
    for offset in (2..rows.len()).step_by(9) {
        let name = field(rows[offset], "In state ", ":");
        assert!(!name.is_empty());
        let mut branches = [(false, 0, ""); 2];
        for (value, branch) in branches.iter_mut().enumerate() {
            let i = offset + 1 + 4 * value;
            assert_eq!(rows[i], format!("If the current value is {value}:"));
            let write = match field(rows[i + 1], "- Write the value ", ".") {
                "0" => false,
                "1" => true,
                _ => panic!("Invalid write"),
            };
            let direction = match field(rows[i + 2], "- Move one slot to the ", ".") {
                "left" => -1,
                "right" => 1,
                _ => panic!("Invalid move"),
            };
            *branch = (
                write,
                direction,
                field(rows[i + 3], "- Continue with state ", "."),
            );
        }
        assert!(rules.insert(name, branches).is_none());
    }
    assert!(
        rules.contains_key(state)
            && rules
                .values()
                .all(|pair| pair.iter().all(|(_, _, next)| rules.contains_key(next)))
    );
    let mut tape = HashSet::new();
    let mut position = 0i64;
    for _ in 0..steps {
        let (write, direction, next) = rules[state][usize::from(tape.contains(&position))];
        if write {
            tape.insert(position);
        } else {
            tape.remove(&position);
        }
        position += direction;
        state = next;
    }
    tape.len()
}
fn main() {
    assert_eq!(checksum("Begin in state A.\nPerform a diagnostic checksum after 2 steps.\nIn state A:\nIf the current value is 0:\n- Write the value 1.\n- Move one slot to the right.\n- Continue with state A.\nIf the current value is 1:\n- Write the value 0.\n- Move one slot to the left.\n- Continue with state A."),2);
    println!(
        "Rust: {}",
        checksum(&std::fs::read_to_string("../input.txt").unwrap())
    );
}
