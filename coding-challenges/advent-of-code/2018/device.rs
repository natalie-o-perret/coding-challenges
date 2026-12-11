use std::collections::HashSet;
use std::convert::TryInto;
pub const OPS: [&str; 16] = [
    "addr", "addi", "mulr", "muli", "banr", "bani", "borr", "bori", "setr", "seti", "gtir", "gtri",
    "gtrr", "eqir", "eqri", "eqrr",
];
type Ins = [i64; 4];
fn ra(op: i64) -> bool {
    matches!(op, 0..=8 | 11 | 12 | 14 | 15)
}
fn rb(op: i64) -> bool {
    matches!(op, 0 | 2 | 4 | 6 | 10 | 12 | 13 | 15)
}
fn apply([op, a, b, c]: Ins, r: &mut [i64]) -> bool {
    let valid = |x: i64| x >= 0 && (x as usize) < r.len();
    if !(0..16).contains(&op) || !valid(c) || ra(op) && !valid(a) || rb(op) && !valid(b) {
        return false;
    }
    let x = if ra(op) { r[a as usize] } else { a };
    let y = if rb(op) { r[b as usize] } else { b };
    r[c as usize] = match op {
        0 | 1 => x.checked_add(y).expect("overflow"),
        2 | 3 => x.checked_mul(y).expect("overflow"),
        4 | 5 => x & y,
        6 | 7 => x | y,
        8 | 9 => x,
        10..=12 => i64::from(x > y),
        _ => i64::from(x == y),
    };
    true
}
fn nums(s: &str) -> Vec<i64> {
    let tokens: Vec<_> = if let Some(rest) = s
        .strip_prefix("Before:")
        .or_else(|| s.strip_prefix("After:"))
    {
        let body = rest
            .trim()
            .strip_prefix('[')
            .and_then(|s| s.strip_suffix(']'))
            .expect("sample brackets");
        body.split(',').map(str::trim).collect()
    } else {
        s.split_whitespace().collect()
    };
    assert_eq!(tokens.len(), 4);
    tokens
        .into_iter()
        .map(|s| s.parse().expect("integer"))
        .collect()
}
fn search(m: &[u16; 16], a: &mut [i64; 16], used: u16, answers: &mut Vec<[i64; 16]>) {
    if answers.len() > 1 {
        return;
    }
    let i = (0..16)
        .filter(|&i| a[i] < 0)
        .min_by_key(|&i| (m[i] & !used).count_ones());
    if let Some(i) = i {
        for op in 0..16 {
            let bit = 1 << op;
            if m[i] & bit != 0 && used & bit == 0 {
                a[i] = op;
                search(m, a, used | bit, answers);
                a[i] = -1;
            }
        }
    } else {
        answers.push(*a);
    }
}
fn mapping(m: &[u16; 16]) -> [i64; 16] {
    let mut out = vec![];
    search(m, &mut [-1; 16], 0, &mut out);
    assert_eq!(
        out.len(),
        1,
        "opcode mapping must have exactly one bijection"
    );
    out[0]
}
fn day16(s: &str, part: i64) -> i64 {
    let lines: Vec<_> = s.lines().map(str::trim).filter(|s| !s.is_empty()).collect();
    let (mut masks, mut program, mut count, mut i) = ([u16::MAX; 16], vec![], 0, 0);
    while i < lines.len() {
        if lines[i].starts_with("Before:") {
            assert!(i + 2 < lines.len() && !lines[i + 1].contains(':'));
            assert!(i + 2 < lines.len() && lines[i + 2].starts_with("After:"));
            let (before, ins, after) = (nums(lines[i]), nums(lines[i + 1]), nums(lines[i + 2]));
            assert!(
                before.len() == 4
                    && ins.len() == 4
                    && after.len() == 4
                    && (0..16).contains(&ins[0])
                    && (0..4).contains(&ins[3])
            );
            let mut mask = 0u16;
            for op in 0..16 {
                let mut r = before.clone();
                if apply([op, ins[1], ins[2], ins[3]], &mut r) && r == after {
                    mask |= 1 << op;
                }
            }
            if mask.count_ones() >= 3 {
                count += 1;
            }
            masks[ins[0] as usize] &= mask;
            i += 3;
        } else {
            assert!(!lines[i].contains(':'));
            let ins: Ins = nums(lines[i]).try_into().expect("instruction");
            assert!((0..16).contains(&ins[0]) && (0..4).contains(&ins[3]));
            program.push(ins);
            i += 1;
        }
    }
    if part == 1 {
        return count;
    }
    let table = mapping(&masks);
    let mut r = [0; 4];
    for [op, a, b, c] in program {
        assert!(apply([table[op as usize], a, b, c], &mut r));
    }
    r[0]
}
fn parse(s: &str) -> (usize, Vec<Ins>) {
    let mut lines = s.lines().filter(|s| !s.trim().is_empty());
    let head: Vec<_> = lines.next().expect("ip").split_whitespace().collect();
    assert!(head.len() == 2 && head[0] == "#ip");
    let ip: usize = head[1].parse().unwrap();
    assert!(ip < 6);
    let p = lines
        .map(|line| {
            let w: Vec<_> = line.split_whitespace().collect();
            assert_eq!(w.len(), 4);
            let op = OPS.iter().position(|&x| x == w[0]).expect("opcode") as i64;
            let ins = [
                op,
                w[1].parse().unwrap(),
                w[2].parse().unwrap(),
                w[3].parse().unwrap(),
            ];
            assert!(apply(ins, &mut [0; 6]));
            ins
        })
        .collect();
    (ip, p)
}
fn distinct(v: &[i64]) -> bool {
    v.iter().all(|&x| (0..6).contains(&x)) && v.iter().collect::<HashSet<_>>().len() == v.len()
}
fn accelerate(p: &[Ins], pc: usize, ip: usize, r: &mut [i64; 6]) -> Option<i64> {
    let k = pc as i64;
    let i = ip as i64;
    if pc + 15 <= p.len() {
        let (x, y, t, n, a) = (
            p[pc][3],
            p[pc + 1][3],
            p[pc + 2][3],
            p[pc + 3][2],
            p[pc + 6][3],
        );
        let e = [
            [9, 1, 0, x],
            [9, 1, 0, y],
            [2, x, y, t],
            [15, t, n, t],
            [0, t, i, i],
            [1, i, 1, i],
            [0, x, a, a],
            [1, y, 1, y],
            [12, y, n, t],
            [0, i, t, i],
            [9, k + 1, 0, i],
            [1, x, 1, x],
            [12, x, n, t],
            [0, t, i, i],
            [9, k, 0, i],
        ];
        let block: Vec<_> = p[pc..pc + 15]
            .iter()
            .map(|&[o, a, b, c]| [o, a, if o == 9 { 0 } else { b }, c])
            .collect();
        if distinct(&[i, x, y, t, n, a]) && block == e && r[n as usize] > 0 {
            let target = r[n as usize];
            let mut d = 1;
            while d <= target / d {
                if target % d == 0 {
                    r[a as usize] = r[a as usize].checked_add(d).unwrap();
                    if d != target / d {
                        r[a as usize] = r[a as usize].checked_add(target / d).unwrap();
                    }
                }
                d += 1;
            }
            r[x as usize] = target.checked_add(1).unwrap();
            r[y as usize] = r[x as usize];
            r[t as usize] = 1;
            r[ip] = k + 14;
            return Some(k + 15);
        }
    }
    if pc + 11 <= p.len() {
        let (q, t, n) = (p[pc][3], p[pc + 1][3], p[pc + 3][2]);
        let e = [
            [9, 0, 0, q],
            [1, q, 1, t],
            [3, t, 256, t],
            [12, t, n, t],
            [0, t, i, i],
            [1, i, 1, i],
            [9, k + 8, 0, i],
            [1, q, 1, q],
            [9, k, 0, i],
            [8, q, 0, n],
            [9, p[pc + 10][1], 0, i],
        ];
        let block: Vec<_> = p[pc..pc + 11]
            .iter()
            .map(|&[o, a, b, c]| [o, a, if o == 8 || o == 9 { 0 } else { b }, c])
            .collect();
        if distinct(&[i, q, t, n])
            && block == e
            && r[n as usize] >= 0
            && r[n as usize] <= i64::MAX - 256
        {
            r[q as usize] = r[n as usize] / 256;
            r[t as usize] = 1;
            r[n as usize] = r[q as usize];
            r[ip] = p[pc + 10][1];
            return Some(r[ip] + 1);
        }
    }
    None
}
fn day19(s: &str, part: i64) -> i64 {
    let (ip, p) = parse(s);
    let mut r = [0; 6];
    r[0] = part - 1;
    let mut pc = 0i64;
    while pc >= 0 && (pc as usize) < p.len() {
        r[ip] = pc;
        if let Some(next) = accelerate(&p, pc as usize, ip, &mut r) {
            pc = next;
        } else {
            assert!(apply(p[pc as usize], &mut r));
            pc = r[ip].checked_add(1).unwrap();
        }
    }
    r[0]
}
fn day21(s: &str, part: i64) -> i64 {
    let (ip, p) = parse(s);
    assert_ne!(ip, 0);
    let w: Vec<_> = p
        .iter()
        .enumerate()
        .filter(|(_, v)| v[0] == 15 && (v[1] == 0) != (v[2] == 0))
        .map(|(i, _)| i)
        .collect();
    assert_eq!(w.len(), 1);
    let watch = w[0];
    let [_, a, b, f] = p[watch];
    let other = if a == 0 { b } else { a };
    assert!(
        watch + 1 < p.len()
            && f != 0
            && f != ip as i64
            && (p[watch + 1] == [0, f, ip as i64, ip as i64]
                || p[watch + 1] == [0, ip as i64, f, ip as i64])
    );
    let mut exit = watch as i64 + 3;
    let mut exits = HashSet::new();
    while exit >= 0 && (exit as usize) < p.len() {
        let [o, a, _, c] = p[exit as usize];
        assert!(
            exits.insert(exit) && o == 9 && c == ip as i64,
            "true branch must unconditionally halt"
        );
        exit = a.checked_add(1).unwrap();
    }
    for (j, &[o, a, b, c]) in p.iter().enumerate() {
        assert!(
            c != 0 && (j == watch || !(ra(o) && a == 0 || rb(o) && b == 0)),
            "r0 must only be read at halt"
        );
    }
    let (mut r, mut pc, mut states, mut values, mut last) =
        ([0; 6], 0i64, HashSet::new(), HashSet::new(), None);
    while pc >= 0 && (pc as usize) < p.len() {
        r[ip] = pc;
        if pc as usize == watch {
            if !states.insert(r) {
                return last.unwrap();
            }
            if r[other as usize] >= 0 && values.insert(r[other as usize]) {
                if last.is_none() || part == 2 {
                    last = Some(r[other as usize]);
                }
            }
            r[f as usize] = 0;
            pc += 1;
        } else if let Some(next) = accelerate(&p, pc as usize, ip, &mut r) {
            pc = next;
        } else {
            assert!(apply(p[pc as usize], &mut r));
            pc = r[ip].checked_add(1).unwrap();
        }
    }
    panic!("false continuation must reach a repeating checkpoint state")
}
pub fn solve(s: &str, day: i64, part: i64) -> i64 {
    match day {
        16 => day16(s, part),
        19 => day19(s, part),
        21 => day21(s, part),
        _ => panic!("day"),
    }
}
pub fn self_test() {
    let divisor = "#ip 5\nseti 6 0 4\nseti 1 0 1\nseti 1 0 2\nmulr 1 2 3\neqrr 3 4 3\naddr 3 5 5\naddi 5 1 5\naddr 1 0 0\naddi 2 1 2\ngtrr 2 4 3\naddr 5 3 5\nseti 2 0 5\naddi 1 1 1\ngtrr 1 4 3\naddr 3 5 5\nseti 1 0 5\naddi 0 1000 0\nseti 99 0 5";
    assert_eq!(day19(divisor, 2), 1013);
    let division = "#ip 5\nseti 1000000000000 0 1\nseti 0 0 2\naddi 2 1 3\nmuli 3 256 3\ngtrr 3 1 3\naddr 3 5 5\naddi 5 1 5\nseti 9 0 5\naddi 2 1 2\nseti 1 0 5\nsetr 2 0 1\nseti 11 0 5\neqrr 1 0 3\naddr 3 5 5\nseti 0 0 5";
    assert_eq!(day21(division, 1), 3906250000);
    assert_eq!(day21(division, 2), 0);
    assert_eq!(
        day16("Before: [3, 2, 1, 1]\n9 2 1 2\nAfter: [3, 2, 2, 1]", 1),
        1
    );
    assert_eq!(
        mapping(&std::array::from_fn(|i| if i == 1 { 3 } else { 1 << i })),
        std::array::from_fn(|i| i as i64)
    );
    assert_eq!(day19("#ip 5\naddi 0 7 0\nseti 99 0 5", 2), 8);
    let s = "#ip 5\naddi 1 1 1\nbani 1 3 1\neqrr 1 0 2\naddr 2 5 5\nseti -1 0 5";
    assert_eq!(day21(s, 1), 1);
    assert_eq!(day21(s, 2), 0);
    let duplicate="#ip 5\nseti 0 0 2\nseti 1 0 1\ngtri 2 1 3\naddr 1 3 1\neqrr 1 0 3\naddr 3 5 5\nseti 7 0 5\nseti 99 0 5\naddi 2 1 2\ngtri 2 2 3\naddr 3 5 5\nseti 0 0 5\nseti 0 0 2\nseti 0 0 5";
    assert_eq!(day21(duplicate, 1), 1);
    assert_eq!(day21(duplicate, 2), 2);
}
