fn solve(source: &str, part2: bool) -> i128 {
    let s = source.as_bytes();
    let (mut i, mut enabled, mut total) = (0, true, 0i128);
    while i < s.len() {
        if s[i..].starts_with(b"do()") {
            enabled = true;
            i += 4;
            continue;
        }
        if s[i..].starts_with(b"don't()") {
            enabled = false;
            i += 7;
            continue;
        }
        if s[i..].starts_with(b"mul(") {
            let mut j = i + 4;
            let mut a = 0i128;
            let mut b = 0i128;
            let start = j;
            while j < s.len() && s[j].is_ascii_digit() {
                a = a * 10 + (s[j] - b'0') as i128;
                j += 1;
                if j - start > 3 {
                    break;
                }
            }
            if j > start && j - start <= 3 && j < s.len() && s[j] == b',' {
                j += 1;
                let start = j;
                while j < s.len() && s[j].is_ascii_digit() {
                    b = b * 10 + (s[j] - b'0') as i128;
                    j += 1;
                    if j - start > 3 {
                        break;
                    }
                }
                if j > start && j - start <= 3 && j < s.len() && s[j] == b')' {
                    if enabled || !part2 {
                        total = total.checked_add(a * b).unwrap();
                    }
                    i = j + 1;
                    continue;
                }
            }
        }
        i += 1;
    }
    total
}

fn main() {
    assert_eq!(
        solve("mul(2,3)don't()mul(5,4)do()mul(3,7)mul(1000,2)", false),
        47
    );
    assert_eq!(
        solve("mul(2,3)don't()mul(5,4)do()mul(3,7)mul(1000,2)", true),
        27
    );
    let s = std::fs::read_to_string("../input.txt").expect("read input");
    println!("Rust: {}", solve(&s, false));
}
