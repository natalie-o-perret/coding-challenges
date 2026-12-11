fn solve(s: &str, part: u8) -> String {
    let board: Vec<&[u8]> = if part == 1 {
        vec![b"123", b"456", b"789"]
    } else {
        vec![b"  1  ", b" 234 ", b"56789", b" ABC ", b"  D  "]
    };
    let (mut x, mut y) = if part == 1 { (1i32, 1i32) } else { (0, 2) };
    let mut out = String::new();
    for line in s.trim().lines() {
        for c in line.bytes() {
            let (dx, dy) = match c {
                b'U' => (0, -1),
                b'D' => (0, 1),
                b'L' => (-1, 0),
                b'R' => (1, 0),
                _ => panic!("invalid direction"),
            };
            let (a, b) = (x + dx, y + dy);
            if b >= 0
                && (b as usize) < board.len()
                && a >= 0
                && (a as usize) < board[b as usize].len()
                && board[b as usize][a as usize] != b' '
            {
                x = a;
                y = b;
            }
        }
        out.push(board[y as usize][x as usize] as char);
    }
    out
}
fn main() {
    assert_eq!(
        solve("ULL\nRRDDD\nLURDL\nUUUUD", 2),
        ["1985", "5DB3"][2 as usize - 1]
    );
    let input = std::fs::read_to_string("../input.txt").unwrap();
    println!("Rust: {}", solve(&input, 2));
}
