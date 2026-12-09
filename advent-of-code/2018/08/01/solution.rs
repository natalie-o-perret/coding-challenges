use std::convert::TryFrom;
struct Frame {
    children: usize,
    metadata: usize,
    values: Vec<u64>,
}
fn header(data: &[u64], index: &mut usize) -> Result<Frame, String> {
    if data.len() - *index < 2 {
        return Err("Truncated header".into());
    }
    let children = usize::try_from(data[*index]).map_err(|_| "Count overflow")?;
    let metadata = usize::try_from(data[*index + 1]).map_err(|_| "Count overflow")?;
    *index += 2;
    Ok(Frame {
        children,
        metadata,
        values: Vec::new(),
    })
}
fn solve(source: &str) -> Result<(u64, u64), String> {
    let data: Vec<u64> = source
        .split_whitespace()
        .map(|t| {
            if !t.bytes().all(|b| b.is_ascii_digit()) {
                return Err("Invalid integer".to_string());
            }
            t.parse().map_err(|_| "Integer overflow".to_string())
        })
        .collect::<Result<_, _>>()?;
    let (mut index, mut total) = (0, 0u64);
    let mut stack = vec![header(&data, &mut index)?];
    let mut value = 0u64;
    while let Some(frame) = stack.last_mut() {
        if frame.children > 0 {
            frame.children -= 1;
            stack.push(header(&data, &mut index)?);
            continue;
        }
        if frame.metadata > data.len() - index {
            return Err("Truncated metadata".into());
        }
        value = 0;
        for &n in &data[index..index + frame.metadata] {
            total = total.checked_add(n).ok_or("Sum overflow")?;
            let add = if frame.values.is_empty() {
                n
            } else {
                n.checked_sub(1)
                    .and_then(|n| usize::try_from(n).ok())
                    .and_then(|n| frame.values.get(n).copied())
                    .unwrap_or(0)
            };
            value = value.checked_add(add).ok_or("Value overflow")?;
        }
        index += frame.metadata;
        stack.pop();
        if let Some(parent) = stack.last_mut() {
            parent.values.push(value);
        }
    }
    if index != data.len() {
        return Err("Trailing data".into());
    }
    Ok((total, value))
}
fn checks() {
    assert_eq!(
        solve("2 3 0 3 10 11 12 1 1 0 1 99 2 1 1 2").unwrap(),
        (138, 66)
    );
    assert_eq!(solve("1 3 0 1 7 0 1 2").unwrap(), (10, 7));
    for invalid in ["", "0", "0 1", "0 0 1", "-1 0", "0 -1"] {
        assert!(solve(invalid).is_err());
    }
}
fn main() {
    checks();
    let input = std::fs::read_to_string("../input.txt").unwrap();
    println!("Rust: {}", solve(&input).unwrap().0);
}
