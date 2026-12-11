use std::fs;

fn literal_overhead(literal: &str) -> Result<usize, &'static str> {
    let bytes = literal.as_bytes();
    if bytes.len() < 2 || bytes[0] != b'"' || bytes[bytes.len() - 1] != b'"' {
        return Err("Expected a quoted literal");
    }
    let (mut index, mut overhead) = (1, 2);
    while index < bytes.len() - 1 {
        match bytes[index] {
            b'"' | 0..=31 => return Err("Unescaped quote or control character"),
            b'\\' => {
                if index + 1 < bytes.len() - 1 && matches!(bytes[index + 1], b'\\' | b'"') {
                    overhead += 1;
                    index += 2;
                } else if index + 3 < bytes.len() - 1
                    && bytes[index + 1] == b'x'
                    && bytes[index + 2].is_ascii_hexdigit()
                    && bytes[index + 3].is_ascii_hexdigit()
                {
                    overhead += 3;
                    index += 4;
                } else {
                    return Err("Invalid escape");
                }
            }
            _ => index += 1,
        }
    }
    Ok(overhead)
}

fn main() {
    assert_eq!(
        [r#""""#, r#""abc""#, r#""aaa\"aaa""#, r#""\x27""#]
            .iter()
            .map(|line| literal_overhead(line).unwrap())
            .sum::<usize>(),
        12
    );
    assert_eq!(literal_overhead(r#""\\""#), Ok(3));
    assert_eq!(literal_overhead("\"e\u{301}🙂\""), Ok(2));
    for invalid in [
        "",
        "\"",
        "abc",
        r#""\q""#,
        r#""\x0""#,
        r#""\xgg""#,
        r#""a"b""#,
        "\"\\\"",
        "\"\t\"",
    ] {
        assert!(literal_overhead(invalid).is_err());
    }
    let input = fs::read_to_string("../input.txt").expect("Cannot read input");
    let answer: usize = input
        .lines()
        .map(|line| literal_overhead(line).expect("Invalid literal"))
        .sum();
    println!("Rust: {answer}");
}
