fn run(code: &[(&str, i64)], flip: usize) -> (bool, i64, i64) {
    let mut seen = vec![false; code.len()];
    let (mut pc, mut acc) = (0i64, 0i64);
    while pc >= 0 && (pc as usize) < code.len() && !seen[pc as usize] {
        let i = pc as usize;
        seen[i] = true;
        let (mut op, n) = code[i];
        if i == flip {
            op = if op == "jmp" { "nop" } else { "jmp" };
        }
        if op == "acc" {
            acc = match acc.checked_add(n) {
                Some(value) => value,
                None => return (false, acc, -1),
            };
        }
        pc = match pc.checked_add(if op == "jmp" { n } else { 1 }) {
            Some(value) => value,
            None => return (false, acc, -1),
        };
    }
    (pc == code.len() as i64, acc, pc)
}
pub fn solve(text: &str, part: usize) -> i64 {
    let code: Vec<_> = text
        .lines()
        .map(|line| {
            let (op, n) = line.split_once(' ').expect("invalid instruction");
            assert!(
                ["acc", "jmp", "nop"].contains(&op)
                    && n.len() > 1
                    && (n.starts_with('+') || n.starts_with('-'))
                    && n.as_bytes()[1..].iter().all(|c| c.is_ascii_digit())
            );
            (op, n.parse::<i64>().expect("argument out of range"))
        })
        .collect();
    assert!(!code.is_empty());
    if part == 1 {
        let (_, acc, pc) = run(&code, usize::MAX);
        assert!(
            pc >= 0 && pc <= code.len() as i64,
            "invalid program counter"
        );
        return acc;
    }
    for (i, (op, _)) in code.iter().enumerate() {
        if *op != "acc" {
            let (done, acc, _) = run(&code, i);
            if done {
                return acc;
            }
        }
    }
    panic!("no repair")
}
