const COMMANDS: &[u8] = b"A^v<>";
fn pad(rows: &[&str]) -> Vec<(u8, i32, i32)> {
    rows.iter()
        .enumerate()
        .flat_map(|(y, row)| {
            row.bytes()
                .enumerate()
                .filter(|&(_, c)| c != b' ')
                .map(move |(x, c)| (c, x as i32, y as i32))
        })
        .collect()
}
fn costs(pad: &[(u8, i32, i32)], lower: &[[u64; 128]; 128]) -> [[u64; 128]; 128] {
    let mut result = [[0; 128]; 128];
    let inf = u64::MAX / 4;
    for (source, &(a, _, _)) in pad.iter().enumerate() {
        let mut d = vec![inf; pad.len() * 5];
        let mut used = vec![false; d.len()];
        d[source * 5] = 0;
        for _ in 0..d.len() {
            let state = (0..d.len())
                .filter(|&i| !used[i])
                .min_by_key(|&i| d[i])
                .unwrap();
            used[state] = true;
            let (p, last) = (state / 5, state % 5);
            let (_, x, y) = pad[p];
            for (c, dx, dy) in [(b'^', 0, -1), (b'v', 0, 1), (b'<', -1, 0), (b'>', 1, 0)] {
                if let Some(q) = pad.iter().position(|&(_, u, v)| u == x + dx && v == y + dy) {
                    let v = q * 5 + COMMANDS.iter().position(|&k| k == c).unwrap();
                    d[v] = d[v].min(d[state] + lower[COMMANDS[last] as usize][c as usize]);
                }
            }
        }
        for (target, &(b, _, _)) in pad.iter().enumerate() {
            result[a as usize][b as usize] = (0..5)
                .map(|k| d[target * 5 + k] + lower[COMMANDS[k] as usize][b'A' as usize])
                .min()
                .unwrap();
        }
    }
    result
}
pub fn solve(text: &str, depth: usize) -> u64 {
    let mut lower = [[1; 128]; 128];
    for _ in 0..depth {
        lower = costs(&pad(&[" ^A", "<v>"]), &lower);
    }
    let numeric = costs(&pad(&["789", "456", "123", " 0A"]), &lower);
    text.lines()
        .map(|code| {
            let code = code.trim();
            let digits = code.strip_suffix('A').unwrap();
            assert!(!digits.is_empty() && digits.bytes().all(|c| c.is_ascii_digit()));
            let mut prev = b'A';
            let mut n = 0u64;
            for c in code.bytes() {
                n = n.checked_add(numeric[prev as usize][c as usize]).unwrap();
                prev = c;
            }
            n.checked_mul(digits.parse().unwrap()).unwrap()
        })
        .try_fold(0u64, |a, b| a.checked_add(b))
        .unwrap()
}
