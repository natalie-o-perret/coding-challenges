#[path = "../../common/md5.rs"]
mod md5;
fn solve(code: &str, longest: bool) -> String {
    assert!(!code.is_empty() && code.is_ascii() && !code.chars().any(char::is_whitespace));
    let mut queue = std::collections::VecDeque::from([(0i32, 0i32, String::new())]);
    let mut best = None;
    while let Some((x, y, path)) = queue.pop_front() {
        if (x, y) == (3, 3) {
            if !longest {
                return path;
            }
            best = Some(path.len());
            continue;
        }
        let hash = md5::hex(&format!("{code}{path}"));
        for (i, (dx, dy, c)) in [(0, -1, 'U'), (0, 1, 'D'), (-1, 0, 'L'), (1, 0, 'R')]
            .iter()
            .enumerate()
        {
            let (xx, yy) = (x + dx, y + dy);
            if (b'b'..=b'f').contains(&hash.as_bytes()[i])
                && (0..4).contains(&xx)
                && (0..4).contains(&yy)
            {
                queue.push_back((xx, yy, format!("{path}{c}")));
            }
        }
    }
    best.expect("No route to vault").to_string()
}
fn main() {
    assert_eq!(solve("ihgpwlah", false), "DDRRRD");
    assert_eq!(solve("ihgpwlah", true), "370");
    println!(
        "Rust: {}",
        solve(
            std::fs::read_to_string("../input.txt").unwrap().trim(),
            false
        )
    );
}
