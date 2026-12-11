use num_bigint::BigInt;
use num_rational::BigRational;
use std::collections::HashMap;
fn apply(a: BigRational, b: BigRational, op: &str) -> BigRational {
    match op {
        "+" => a + b,
        "-" => a - b,
        "*" => a * b,
        "/" => a / b,
        _ => panic!("operator"),
    }
}
fn value(
    name: &str,
    human: Option<&BigRational>,
    expressions: &HashMap<String, Vec<String>>,
) -> BigRational {
    if name == "humn" {
        if let Some(v) = human {
            return v.clone();
        }
    }
    let w = &expressions[name];
    if w.len() == 1 {
        BigRational::from_integer(w[0].parse::<BigInt>().unwrap())
    } else {
        apply(
            value(&w[0], human, expressions),
            value(&w[2], human, expressions),
            &w[1],
        )
    }
}
fn depends(name: &str, expressions: &HashMap<String, Vec<String>>) -> bool {
    let w = &expressions[name];
    name == "humn" || w.len() == 3 && (depends(&w[0], expressions) || depends(&w[2], expressions))
}
pub fn solve(s: &str, part: u8) -> String {
    let expressions: HashMap<String, Vec<String>> = s
        .lines()
        .map(|l| {
            let (n, e) = l.split_once(": ").unwrap();
            let w: Vec<_> = e.split_whitespace().map(str::to_string).collect();
            assert!(w.len() == 1 || w.len() == 3);
            (n.to_string(), w)
        })
        .collect();
    let answer = if part == 1 {
        value("root", None, &expressions)
    } else {
        let root = &expressions["root"];
        assert_eq!(root.len(), 3);
        let (a, b) = (&root[0], &root[2]);
        assert_ne!(
            depends(a, &expressions),
            depends(b, &expressions),
            "root needs one unknown branch"
        );
        let (mut node, mut target) = if depends(a, &expressions) {
            (a.clone(), value(b, None, &expressions))
        } else {
            (b.clone(), value(a, None, &expressions))
        };
        while node != "humn" {
            let w = &expressions[&node];
            assert_eq!(w.len(), 3);
            let left = depends(&w[0], &expressions);
            assert_ne!(
                left,
                depends(&w[2], &expressions),
                "non-invertible expression"
            );
            if left {
                let known = value(&w[2], None, &expressions);
                target = match w[1].as_str() {
                    "+" => target - known,
                    "-" => target + known,
                    "*" => target / known,
                    "/" => target * known,
                    _ => panic!("operator"),
                };
                node = w[0].clone();
            } else {
                let known = value(&w[0], None, &expressions);
                target = match w[1].as_str() {
                    "+" => target - known,
                    "-" => known - target,
                    "*" => target / known,
                    "/" => known / target,
                    _ => panic!("operator"),
                };
                node = w[2].clone();
            }
        }
        assert_eq!(
            value(a, Some(&target), &expressions),
            value(b, Some(&target), &expressions),
            "invalid candidate"
        );
        target
    };
    assert!(answer.is_integer());
    answer.to_integer().to_string()
}
