use std::collections::HashSet;
pub fn run(p: &[u8], mut a: u64, mut b: u64, mut c: u64, cap: usize) -> Option<Vec<u8>> {
    let mut ip = 0usize;
    let mut output = vec![];
    let mut seen = HashSet::new();
    while ip < p.len() {
        if !seen.insert((ip, a, b, c)) {
            return None;
        }
        assert!(ip + 1 < p.len(), "Truncated instruction");
        let (op, v) = (p[ip], p[ip + 1]);
        assert!(!([0, 2, 5, 6, 7].contains(&op) && v == 7), "Invalid combo");
        let combo = match v {
            0..=3 => v as u64,
            4 => a,
            5 => b,
            6 => c,
            _ => 0,
        };
        let divided = if combo >= 64 { 0 } else { a >> combo };
        let mut next = ip + 2;
        match op {
            0 => a = divided,
            1 => b ^= v as u64,
            2 => b = combo % 8,
            3 => {
                if a != 0 {
                    next = v as usize
                }
            }
            4 => b ^= c,
            5 => {
                output.push((combo % 8) as u8);
                if output.len() > cap {
                    return None;
                }
            }
            6 => b = divided,
            7 => c = divided,
            _ => panic!("Invalid opcode"),
        };
        ip = next;
    }
    Some(output)
}
pub fn loop_shift(p: &[u8]) -> u32 {
    if !p.ends_with(&[3, 0]) {
        return 0;
    }
    let (mut b, mut c, mut shifts, mut shift, mut outputs) = (false, false, 0, 0, 0);
    for pair in p[..p.len() - 2].chunks_exact(2) {
        let (op, v) = (pair[0], pair[1]);
        if op == 3
            || ([0, 2, 5, 6, 7].contains(&op) && ((v == 5 && !b) || (v == 6 && !c)))
            || (op == 1 && !b)
            || (op == 4 && !(b && c))
        {
            return 0;
        }
        if op == 0 {
            if !(1..=3).contains(&v) {
                return 0;
            }
            shifts += 1;
            shift = v as u32;
        }
        if [1, 2, 4, 6].contains(&op) {
            b = true;
        }
        if op == 7 {
            c = true;
        }
        if op == 5 {
            outputs += 1;
        }
    }
    if shifts == 1 && outputs == 1 {
        shift
    } else {
        0
    }
}
pub fn quine(p: &[u8], b: u64, c: u64) -> u64 {
    let shift = loop_shift(p);
    let answer;
    if shift > 0 {
        // A loses shift bits and B/C have no incoming reads, so upper chunks reproduce suffixes.
        let mut candidates = vec![0u64];
        for i in (0..p.len()).rev() {
            let mut next = vec![];
            for high in candidates {
                if high > u64::MAX >> shift {
                    continue;
                }
                for low in 0..1u64 << shift {
                    let a = (high << shift) | low;
                    if run(p, a, b, c, p.len() - i).as_deref() == Some(&p[i..]) {
                        next.push(a);
                    }
                }
            }
            assert!(!next.is_empty(), "No quine within uint64");
            candidates = next;
        }
        answer = *candidates.iter().min().unwrap();
    } else {
        // shortcut: unusual loops use exhaustive search, add symbolic execution if needed for speed.
        let mut a = 1u64;
        while run(p, a, b, c, p.len()).as_deref() != Some(p) {
            a = a.checked_add(1).expect("Search exhausted uint64");
        }
        answer = a;
    }
    assert_eq!(run(p, answer, b, c, p.len()).as_deref(), Some(p));
    answer
}
pub fn solve(text: &str, part: u8) -> String {
    let lines: Vec<_> = text.lines().filter(|l| !l.trim().is_empty()).collect();
    assert_eq!(lines.len(), 4);
    let mut regs = [0u64; 3];
    for (i, name) in ["Register A: ", "Register B: ", "Register C: "]
        .iter()
        .enumerate()
    {
        regs[i] = lines[i].strip_prefix(name).unwrap().parse().unwrap();
    }
    let p: Vec<u8> = lines[3]
        .strip_prefix("Program: ")
        .unwrap()
        .split(',')
        .map(|s| s.parse().unwrap())
        .collect();
    assert!(!p.is_empty() && p.len() % 2 == 0 && p.iter().all(|&v| v <= 7));
    assert!(p
        .chunks_exact(2)
        .all(|v| !([0, 2, 5, 6, 7].contains(&v[0]) && v[1] == 7)));
    if part == 2 {
        quine(&p, regs[1], regs[2]).to_string()
    } else {
        run(&p, regs[0], regs[1], regs[2], usize::MAX)
            .expect("Non-terminating program")
            .iter()
            .map(u8::to_string)
            .collect::<Vec<_>>()
            .join(",")
    }
}
