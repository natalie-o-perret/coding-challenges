use std::fs;

fn has_two_pairs(password: &[u8]) -> bool {
    let mut pairs = [false; 26];
    let mut i = 0;
    while i + 1 < password.len() {
        if password[i] == password[i + 1] {
            pairs[(password[i] - b'a') as usize] = true;
            i += 2;
        } else {
            i += 1;
        }
    }
    pairs.iter().filter(|&&found| found).count() >= 2
}

fn valid(password: &[u8]) -> bool {
    !password.iter().any(|c| b"iol".contains(c))
        && password
            .windows(3)
            .any(|w| w[0] + 1 == w[1] && w[1] + 1 == w[2])
        && has_two_pairs(password)
}

fn increment(password: &mut [u8]) {
    let mut i = password.len();
    loop {
        assert!(i > 0, "No next eight-letter password");
        i -= 1;
        if password[i] != b'z' {
            password[i] += 1;
            break;
        }
        password[i] = b'a';
    }
    if let Some(i) = password.iter().position(|c| b"iol".contains(c)) {
        password[i] += 1;
        password[i + 1..].fill(b'a');
    }
}

fn next_password(password: &str) -> String {
    assert!(password.len() == 8 && password.bytes().all(|c| c.is_ascii_lowercase()));
    let mut candidate = password.as_bytes().to_vec();
    loop {
        increment(&mut candidate);
        if valid(&candidate) {
            return String::from_utf8(candidate).unwrap();
        }
    }
}

fn main() {
    assert!(!has_two_pairs(b"aaaa"));
    assert!(!valid(b"abcaaaaa"));
    assert!(!valid(b"hijklmmn"));
    assert_eq!(next_password("abcdefgh"), "abcdffaa");
    assert_eq!(next_password("abcdffaa"), "abcdffbb");
    assert_eq!(next_password("ghijklmn"), "ghjaabcc");
    let input = fs::read_to_string("../input.txt").expect("Cannot read input");
    println!("Rust: {}", next_password(&next_password(input.trim())));
}
