use std::fs;

fn encoding_overhead(literal: &str) -> usize {
    2 + literal.bytes().filter(|&c| c == b'"' || c == b'\\').count()
}

fn main() {
    assert_eq!(
        [r#""""#, r#""abc""#, r#""aaa\"aaa""#, r#""\x27""#]
            .iter()
            .map(|line| encoding_overhead(line))
            .sum::<usize>(),
        19
    );
    assert_eq!(encoding_overhead(r#""\\""#), 6);
    assert_eq!(encoding_overhead("\"e\u{301}🙂\""), 4);
    assert_eq!(encoding_overhead(""), 2);
    let input = fs::read_to_string("../input.txt").expect("Cannot read input");
    let answer: usize = input.lines().map(encoding_overhead).sum();
    println!("Rust: {answer}");
}
