fn solve(s: &str, part: u8) -> String {
    let mut count = 0;
    for line in s.trim().lines() {
        let mut inside = false;
        let mut start = 0;
        let mut chunks = Vec::new();
        for (i, c) in line.bytes().enumerate() {
            if c == b'[' || c == b']' {
                assert!(i > start);
                assert_eq!(c, if inside { b']' } else { b'[' });
                chunks.push((&line.as_bytes()[start..i], inside));
                inside = !inside;
                start = i + 1;
            } else {
                assert!(c.is_ascii_lowercase());
            }
        }
        assert!(!inside && start < line.len());
        chunks.push((&line.as_bytes()[start..], false));
        let abba = |c: &&[u8]| {
            c.windows(4)
                .any(|w| w[0] == w[3] && w[1] == w[2] && w[0] != w[1])
        };
        let out: Vec<&[u8]> = chunks
            .iter()
            .filter(|(_, b)| !*b)
            .map(|(c, _)| *c)
            .collect();
        let inn: Vec<&[u8]> = chunks.iter().filter(|(_, b)| *b).map(|(c, _)| *c).collect();
        let ok = if part == 1 {
            out.iter().any(abba) && !inn.iter().any(abba)
        } else {
            out.iter().any(|c| {
                c.windows(3).any(|w| {
                    w[0] == w[2]
                        && w[0] != w[1]
                        && inn
                            .iter()
                            .any(|v| v.windows(3).any(|v| v == [w[1], w[0], w[1]]))
                })
            })
        };
        if ok {
            count += 1;
        }
    }
    count.to_string()
}
fn main() {
    assert_eq!(solve("abba[mnop]qrst\nabcd[bddb]xyyx\naaaa[qwer]tyui\nioxxoj[asdfgh]zxcvbn\naba[bab]xyz\nxyx[xyx]xyx\naaa[kek]eke\nzazbz[bzb]cdb",1),["2","3"][1 as usize-1]);
    let input = std::fs::read_to_string("../input.txt").unwrap();
    println!("Rust: {}", solve(&input, 1));
}
