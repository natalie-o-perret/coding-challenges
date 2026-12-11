use std::collections::{HashMap, HashSet};
use std::fs;

type Circuit = HashMap<String, Vec<String>>;

fn is_wire(value: &str) -> bool {
    !value.is_empty() && value.bytes().all(|c| c.is_ascii_lowercase())
}

fn check_operand(value: &str) {
    assert!(
        is_wire(value)
            || (!value.is_empty()
                && value.bytes().all(|c| c.is_ascii_digit())
                && value.parse::<u16>().is_ok()),
        "Invalid operand: {}",
        value
    );
}

fn parse(source: &str) -> Circuit {
    let mut circuit = Circuit::new();
    for line in source.lines().filter(|line| !line.trim().is_empty()) {
        let tokens: Vec<&str> = line.split_whitespace().collect();
        assert!(
            tokens.len() >= 3
                && tokens[tokens.len() - 2] == "->"
                && is_wire(tokens[tokens.len() - 1]),
            "Invalid instruction: {}",
            line
        );
        let wire = tokens[tokens.len() - 1];
        let expression = &tokens[..tokens.len() - 2];
        match expression {
            [value] => check_operand(value),
            ["NOT", value] => check_operand(value),
            [left, "AND" | "OR" | "LSHIFT" | "RSHIFT", right] => {
                check_operand(left);
                check_operand(right);
            }
            _ => panic!("Invalid expression: {}", line),
        }
        assert!(
            circuit
                .insert(
                    wire.to_string(),
                    expression.iter().map(|value| value.to_string()).collect()
                )
                .is_none(),
            "Duplicate wire: {}",
            wire
        );
    }
    circuit
}

fn resolve(
    wire: &str,
    circuit: &Circuit,
    cache: &mut HashMap<String, u16>,
    visiting: &mut HashSet<String>,
) -> u16 {
    if let Ok(value) = wire.parse::<u16>() {
        return value;
    }
    if let Some(&value) = cache.get(wire) {
        return value;
    }
    let expression = circuit
        .get(wire)
        .unwrap_or_else(|| panic!("Missing wire: {}", wire));
    assert!(
        visiting.insert(wire.to_string()),
        "Circuit cycle at {}",
        wire
    );
    let value = match expression.as_slice() {
        [value] => resolve(value, circuit, cache, visiting),
        [_, value] => !resolve(value, circuit, cache, visiting),
        [left, op, right] => {
            let l = resolve(left, circuit, cache, visiting);
            let r = resolve(right, circuit, cache, visiting);
            match op.as_str() {
                "AND" => l & r,
                "OR" => l | r,
                "LSHIFT" => l.checked_shl(u32::from(r)).unwrap_or(0),
                "RSHIFT" => l.checked_shr(u32::from(r)).unwrap_or(0),
                _ => panic!("Invalid operation"),
            }
        }
        _ => panic!("Invalid expression"),
    };
    visiting.remove(wire);
    cache.insert(wire.to_string(), value);
    value
}

fn evaluate(circuit: &Circuit) -> HashMap<String, u16> {
    let mut cache = HashMap::new();
    let mut visiting = HashSet::new();
    for wire in circuit.keys() {
        resolve(wire, circuit, &mut cache, &mut visiting);
    }
    cache
}

fn solve(source: &str) -> u16 {
    let mut circuit = parse(source);
    let first = evaluate(&circuit)["a"];
    circuit.insert("b".to_string(), vec![first.to_string()]);
    evaluate(&circuit)["a"]
}

fn main() {
    let sample = evaluate(&parse("123 -> x\n456 -> y\nx AND y -> d\nx OR y -> e\nx LSHIFT 2 -> f\ny RSHIFT 2 -> g\nNOT x -> h\nNOT y -> i"));
    assert_eq!(
        ["d", "e", "f", "g", "h", "i"].map(|wire| sample[wire]),
        [72, 507, 492, 114, 65412, 65079]
    );
    assert_eq!(solve("b LSHIFT 1 -> a\n1 -> b"), 4);
    assert_eq!(solve("65535 LSHIFT 1 -> a"), 65534);
    assert_eq!(solve("1 LSHIFT 16 -> a"), 0);
    assert_eq!(solve("NOT 65535 -> a"), 0);
    println!(
        "Rust: {}",
        solve(&fs::read_to_string("../input.txt").expect("Cannot read input"))
    );
}
