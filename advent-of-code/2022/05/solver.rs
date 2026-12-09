pub fn solve(s: &str, part: u8) -> String {
    let (drawing, moves) = s.trim_end_matches('\n').split_once("\n\n").unwrap();
    let rows: Vec<_> = drawing.lines().collect();
    let n = rows.last().unwrap().split_whitespace().count();
    let mut stacks = vec![Vec::<u8>::new(); n];
    for row in rows[..rows.len() - 1].iter().rev() {
        for (i, stack) in stacks.iter_mut().enumerate() {
            if let Some(&c) = row.as_bytes().get(1 + i * 4) {
                if c != b' ' {
                    stack.push(c);
                }
            }
        }
    }
    for line in moves.lines() {
        let w: Vec<_> = line.split_whitespace().collect();
        assert_eq!(w.len(), 6);
        assert_eq!((w[0], w[2], w[4]), ("move", "from", "to"));
        let (count, a, b) = (
            w[1].parse::<usize>().unwrap(),
            w[3].parse::<usize>().unwrap() - 1,
            w[5].parse::<usize>().unwrap() - 1,
        );
        assert!(a < n && b < n && count <= stacks[a].len());
        if a == b {
            continue;
        }
        let cut = stacks[a].len() - count;
        let mut cargo = stacks[a].split_off(cut);
        if part == 1 {
            cargo.reverse();
        }
        stacks[b].extend(cargo);
    }
    String::from_utf8(stacks.iter().map(|v| *v.last().unwrap()).collect()).unwrap()
}
