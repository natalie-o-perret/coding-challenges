use std::fs;

fn valid_input(text: &str) -> bool {
    !text.is_empty() && text.bytes().all(|digit| digit.is_ascii_digit())
}

fn look_and_say(text: &[u8]) -> Vec<u8> {
    let mut output = Vec::with_capacity(text.len() * 2);
    let mut start = 0;
    while start < text.len() {
        let mut end = start + 1;
        while end < text.len() && text[end] == text[start] {
            end += 1;
        }
        output.extend_from_slice((end - start).to_string().as_bytes());
        output.push(text[start]);
        start = end;
    }
    output
}

fn main() {
    for (source, expected) in [
        ("1", "11"),
        ("11", "21"),
        ("21", "1211"),
        ("1211", "111221"),
        ("111221", "312211"),
        ("", ""),
        ("111111111111", "121"),
    ] {
        assert_eq!(look_and_say(source.as_bytes()), expected.as_bytes());
    }
    assert!(valid_input("0123456789"));
    assert!(!valid_input(""));
    assert!(!valid_input("12x"));
    assert!(!valid_input("\u{0661}"));

    let input = fs::read_to_string("../input.txt").expect("Cannot read ../input.txt");
    let seed = input.trim();
    assert!(
        valid_input(seed),
        "Input must be non-empty ASCII decimal digits"
    );
    let mut sequence = seed.as_bytes().to_vec();
    for _ in 0..50 {
        sequence = look_and_say(&sequence);
    }
    println!("Rust: {}", sequence.len());
}
