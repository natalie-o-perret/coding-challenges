#[path = "../../common/md5.rs"]
mod md5;
fn password(door: &str, part: u8, zeros: usize, size: usize) -> String {
    let mut out = vec![0u8; size];
    let mut filled = 0;
    let mut i = 0u64;
    while filled < size {
        let h = md5::hex(&format!("{door}{i}"));
        i += 1;
        if !h.starts_with(&"0".repeat(zeros)) {
            continue;
        }
        let h = h.as_bytes();
        if part == 1 {
            out[filled] = h[zeros];
            filled += 1;
        } else if h[zeros].is_ascii_digit() {
            let p = (h[zeros] - b'0') as usize;
            if p < size && out[p] == 0 {
                out[p] = h[zeros + 1];
                filled += 1;
            }
        }
    }
    String::from_utf8(out).unwrap()
}

fn solve(s: &str, part: u8) -> String {
    let door = s.trim();
    assert!(!door.is_empty() && !door.chars().any(char::is_whitespace));
    password(door, part, 5, 8)
}
fn main() {
    assert_eq!(password("abc", 1, 1, 2), "89");
    assert_eq!(password("abc", 2, 1, 2), "30");
    let input = std::fs::read_to_string("../input.txt").unwrap();
    println!("Rust: {}", solve(&input, 2));
}
