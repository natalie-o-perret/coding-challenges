use serde_json::Value;
use std::fs;

fn total(value: &Value) -> Result<i64, &'static str> {
    let children: Vec<&Value> = match value {
        Value::Number(number) => {
            return number
                .as_i64()
                .ok_or("Expected a signed 64-bit JSON integer");
        }
        Value::Array(values) => values.iter().collect(),
        Value::Object(values) => {
            if values.values().any(|v| v.as_str() == Some("red")) {
                return Ok(0);
            }
            values.values().collect()
        }
        _ => return Ok(0),
    };
    children.into_iter().try_fold(0i64, |sum, child| {
        sum.checked_add(total(child)?).ok_or("Sum overflow")
    })
}

fn solve(source: &str) -> i64 {
    total(&serde_json::from_str::<Value>(source).expect("Invalid JSON")).expect("Invalid number")
}

fn main() {
    assert_eq!(solve(r#"{"a":[1,{"b":"red","c":2},3],"d":4}"#), 8);
    assert_eq!(solve(r#"[-1,{"2":"3","x":4},true,null]"#), 3);
    assert_eq!(solve(r#"["red",1,5]"#), 6);
    assert_eq!(solve(r#"{"red":5,"a":"6"}"#), 5);
    assert_eq!(solve(r#"{"x":"r\u0065d","n":9}"#), 0);
    assert_eq!(solve(r#"{"a":{"x":"red","n":2},"n":3}"#), 3);
    assert_eq!(solve("-7"), -7);
    assert_eq!(solve("[]"), 0);
    assert!(total(&serde_json::from_str::<Value>("[1.5]").unwrap()).is_err());
    let input = fs::read_to_string("../input.txt").expect("Cannot read input");
    println!("Rust: {}", solve(&input));
}
