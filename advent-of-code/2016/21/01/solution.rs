fn rotate(s: &str, n: usize) -> String {
    let n = n % s.len();
    format!("{}{}", &s[s.len() - n..], &s[..s.len() - n])
}
fn apply(s: &str, line: &str, inverse: bool) -> Result<String, String> {
    let t: Vec<_> = line.split_whitespace().collect();
    let index = |v: &str| -> Result<usize, String> {
        let i = v.parse::<usize>().map_err(|_| "Invalid index")?;
        if i >= s.len() {
            return Err("Index out of bounds".into());
        }
        Ok(i)
    };
    let mut chars = s.as_bytes().to_vec();
    match t.as_slice() {
        ["swap", "position", a, "with", "position", b] => {
            chars.swap(index(a)?, index(b)?);
        }
        ["swap", "letter", a, "with", "letter", b] => {
            if a.len() != 1 || b.len() != 1 || !s.contains(*a) || !s.contains(*b) {
                return Err("Unknown letter".into());
            }
            for c in &mut chars {
                if *c == a.as_bytes()[0] {
                    *c = b.as_bytes()[0]
                } else if *c == b.as_bytes()[0] {
                    *c = a.as_bytes()[0]
                }
            }
        }
        ["rotate", dir, n, unit]
            if ["left", "right"].contains(dir) && ["step", "steps"].contains(unit) =>
        {
            let n = n.parse::<usize>().map_err(|_| "Invalid rotation")? % s.len();
            return Ok(rotate(
                s,
                if (*dir == "left") ^ inverse {
                    s.len() - n
                } else {
                    n
                },
            ));
        }
        ["rotate", "based", "on", "position", "of", "letter", c] => {
            if c.len() != 1 || !s.contains(*c) {
                return Err("Unknown letter".into());
            }
            if inverse {
                let mut candidates: Vec<_> = (0..s.len())
                    .map(|i| rotate(s, i))
                    .filter(|p| apply(p, line, false).as_deref() == Ok(s))
                    .collect();
                candidates.sort();
                candidates.dedup();
                return if candidates.len() == 1 {
                    Ok(candidates.remove(0))
                } else {
                    Err("Ambiguous or impossible rotate inversion".into())
                };
            }
            let i = s.find(*c).unwrap();
            return Ok(rotate(s, 1 + i + usize::from(i >= 4)));
        }
        ["reverse", "positions", a, "through", b] => {
            let (a, b) = (index(a)?, index(b)?);
            if a > b {
                return Err("Reversed bounds".into());
            }
            chars[a..=b].reverse();
        }
        ["move", "position", a, "to", "position", b] => {
            let (mut a, mut b) = (index(a)?, index(b)?);
            if inverse {
                std::mem::swap(&mut a, &mut b);
            }
            let c = chars.remove(a);
            chars.insert(b, c);
        }
        _ => return Err("Invalid instruction".into()),
    }
    Ok(String::from_utf8(chars).unwrap())
}
fn solve(source: &str, password: &str, inverse: bool) -> Result<String, String> {
    let mut unique = password.as_bytes().to_vec();
    unique.sort_unstable();
    unique.dedup();
    if password.is_empty() || !password.is_ascii() || unique.len() != password.len() {
        return Err("Password requires distinct ASCII letters".into());
    }
    let mut lines: Vec<_> = source
        .lines()
        .map(str::trim)
        .filter(|s| !s.is_empty())
        .collect();
    if inverse {
        lines.reverse();
    }
    lines
        .iter()
        .try_fold(password.to_string(), |s, l| apply(&s, l, inverse))
}
fn main() {
    assert_eq!(
        solve(
            "swap position 0 with position 7\nmove position 1 to position 6",
            "abcdefgh",
            false
        )
        .unwrap(),
        "hcdefgba"
    );
    let op = "rotate based on position of letter d";
    assert_eq!(
        solve(op, &solve(op, "abcdefgh", false).unwrap(), true).unwrap(),
        "abcdefgh"
    );
    assert!(solve("rotate based on position of letter a", "abcde", true).is_err());
    println!(
        "Rust: {}",
        solve(
            &std::fs::read_to_string("../input.txt").unwrap(),
            "abcdefgh",
            false
        )
        .unwrap()
    );
}
