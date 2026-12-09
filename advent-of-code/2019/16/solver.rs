pub fn parse(text: &str) -> Vec<i64> {
    let text = text.trim();
    assert!(
        !text.is_empty() && text.bytes().all(|c| c.is_ascii_digit()),
        "Invalid signal"
    );
    text.bytes().map(|c| i64::from(c - b'0')).collect()
}
pub fn transform(
    digits: &[i64],
    repeats: usize,
    phases: usize,
    offset: usize,
    width: usize,
) -> String {
    let size = digits.len().checked_mul(repeats).unwrap();
    assert!(repeats > 0 && offset.checked_add(width).unwrap() <= size);
    let mut values: Vec<_> = (offset..size).map(|i| digits[i % digits.len()]).collect();
    for _ in 0..phases {
        if offset >= size / 2 {
            let mut sum = 0;
            for x in values.iter_mut().rev() {
                sum = (sum + *x) % 10;
                *x = sum;
            }
        } else {
            let mut prefix = vec![0i64; values.len() + 1];
            for (i, x) in values.iter().enumerate() {
                prefix[i + 1] = prefix[i] + x;
            }
            values = (offset..size)
                .map(|i| {
                    let step = i + 1;
                    let mut sum = 0;
                    for start in (i..size).step_by(4 * step) {
                        sum += prefix[(start + step).min(size) - offset] - prefix[start - offset];
                        let negative = start + 2 * step;
                        if negative < size {
                            sum -= prefix[(negative + step).min(size) - offset]
                                - prefix[negative - offset];
                        }
                    }
                    sum.abs() % 10
                })
                .collect();
        }
    }
    values[..width]
        .iter()
        .map(|n| char::from(b'0' + *n as u8))
        .collect()
}
pub fn solve(text: &str, part: u8) -> String {
    let p = parse(text);
    if part == 1 {
        transform(&p, 1, 100, 0, 8)
    } else {
        assert!(p.len() >= 7);
        let offset = p[..7].iter().fold(0, |n, d| n * 10 + *d as usize);
        transform(&p, 10000, 100, offset, 8)
    }
}
pub fn self_test() {
    let p = parse("12345678");
    assert_eq!(transform(&p, 1, 4, 0, 8), "01029498");
    assert_eq!(transform(&p, 1, 1, 4, 4), "6158");
    assert_eq!(transform(&p, 1, 4, 1, 7), "1029498");
}
