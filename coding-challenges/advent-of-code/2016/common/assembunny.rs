use std::collections::HashMap;
use std::convert::TryInto;
use std::rc::Rc;

#[derive(Clone, Copy, PartialEq, Eq, Hash)]
enum Operand {
    Register(usize),
    Literal(i64),
}
#[derive(Clone, Copy, PartialEq, Eq, Hash)]
enum Op {
    Cpy,
    Inc,
    Dec,
    Jnz,
    Tgl,
    Out,
}
#[derive(Clone, Copy, PartialEq, Eq, Hash)]
struct Instruction {
    op: Op,
    x: Operand,
    y: Option<Operand>,
}

fn operand(text: &str) -> Operand {
    if text.len() == 1 && (b'a'..=b'd').contains(&text.as_bytes()[0]) {
        Operand::Register((text.as_bytes()[0] - b'a') as usize)
    } else {
        Operand::Literal(text.parse().expect("invalid operand"))
    }
}
fn parse(text: &str) -> Vec<Instruction> {
    let code: Vec<_> = text
        .lines()
        .filter(|l| !l.trim().is_empty())
        .map(|line| {
            let w: Vec<_> = line.split_whitespace().collect();
            let (op, arity) = match w[0] {
                "cpy" => (Op::Cpy, 2),
                "inc" => (Op::Inc, 1),
                "dec" => (Op::Dec, 1),
                "jnz" => (Op::Jnz, 2),
                "tgl" => (Op::Tgl, 1),
                "out" => (Op::Out, 1),
                _ => panic!("unknown instruction: {}", line),
            };
            assert_eq!(w.len(), arity + 1, "invalid instruction: {line}");
            Instruction {
                op,
                x: operand(w[1]),
                y: if arity == 2 {
                    Some(operand(w[2]))
                } else {
                    None
                },
            }
        })
        .collect();
    assert!(!code.is_empty(), "empty program");
    code
}
fn value(r: &[i64; 4], x: Operand) -> i64 {
    match x {
        Operand::Register(i) => r[i],
        Operand::Literal(n) => n,
    }
}
fn jump(i: Instruction, x: Operand, offset: i64) -> bool {
    i.op == Op::Jnz && i.x == x && i.y == Some(Operand::Literal(offset))
}
fn optimise(code: &[Instruction], r: &mut [i64; 4], pc: usize) -> usize {
    if pc + 5 < code.len() {
        let [p, q, s, t, u, v]: [Instruction; 6] = code[pc..pc + 6].try_into().unwrap();
        if let (Operand::Register(a), Operand::Register(b), Operand::Register(d)) = (q.x, s.x, u.x)
        {
            if p.op == Op::Cpy
                && q.op == Op::Inc
                && s.op == Op::Dec
                && u.op == Op::Dec
                && jump(t, s.x, -2)
                && jump(v, u.x, -5)
                && p.y == Some(s.x)
                && a != b
                && a != d
                && b != d
                && p.x != q.x
                && p.x != s.x
                && p.x != u.x
                && value(r, p.x) > 0
                && r[d] > 0
            {
                // Recheck the live code and independent positive counters on every visit.
                r[a] = r[a]
                    .checked_add(value(r, p.x).checked_mul(r[d]).unwrap())
                    .unwrap();
                r[b] = 0;
                r[d] = 0;
                return 6;
            }
        }
    }
    if pc + 2 < code.len() {
        let [p, q, s]: [Instruction; 3] = code[pc..pc + 3].try_into().unwrap();
        if let (Operand::Register(a), Operand::Register(b)) = (p.x, q.x) {
            if p.op == Op::Inc && q.op == Op::Dec && jump(s, q.x, -2) && a != b && r[b] > 0 {
                r[a] = r[a].checked_add(r[b]).unwrap();
                r[b] = 0;
                return 3;
            }
        }
    }
    0
}

fn execute(text: &str, initial_a: i64, initial_c: i64, clock: bool, fast: bool) -> (i64, bool) {
    let mut code = Rc::new(parse(text));
    let mut r = [initial_a, 0, initial_c, 0];
    let (mut ip, mut emitted, mut expected) = (0i64, 0i64, 0i64);
    let mut seen = HashMap::new();
    while ip >= 0 && (ip as usize) < code.len() {
        if clock {
            let state = (ip, r, expected, Rc::clone(&code));
            if let Some(previous) = seen.insert(state, emitted) {
                return (r[0], emitted > previous);
            }
        }
        let pc = ip as usize;
        let skip = if fast { optimise(&code, &mut r, pc) } else { 0 };
        if skip > 0 {
            ip = ip.checked_add(skip as i64).unwrap();
            continue;
        }
        let i = code[pc];
        let mut offset = 1;
        match i.op {
            Op::Cpy => {
                if let Some(Operand::Register(j)) = i.y {
                    r[j] = value(&r, i.x);
                }
            }
            Op::Inc => {
                if let Operand::Register(j) = i.x {
                    r[j] = r[j].checked_add(1).unwrap();
                }
            }
            Op::Dec => {
                if let Operand::Register(j) = i.x {
                    r[j] = r[j].checked_sub(1).unwrap();
                }
            }
            Op::Jnz => {
                if value(&r, i.x) != 0 {
                    offset = value(&r, i.y.unwrap());
                }
            }
            Op::Tgl => {
                let delta = value(&r, i.x);
                if delta >= -ip && delta < code.len() as i64 - ip {
                    let target = ip.checked_add(delta).unwrap();
                    let old = &mut Rc::make_mut(&mut code)[target as usize];
                    old.op = if old.y.is_none() {
                        if old.op == Op::Inc {
                            Op::Dec
                        } else {
                            Op::Inc
                        }
                    } else if old.op == Op::Jnz {
                        Op::Cpy
                    } else {
                        Op::Jnz
                    };
                }
            }
            Op::Out => {
                if clock {
                    if value(&r, i.x) != expected {
                        return (r[0], false);
                    }
                    expected = 1 - expected;
                    emitted = emitted.checked_add(1).unwrap();
                }
            }
        }
        if offset < -ip || offset >= code.len() as i64 - ip {
            return (r[0], false);
        }
        ip = ip.checked_add(offset).unwrap();
    }
    (r[0], false)
}

pub fn run(text: &str, initial_a: i64, initial_c: i64) -> i64 {
    execute(text, initial_a, initial_c, false, true).0
}
pub fn solve(text: &str, initial_c: i64) -> i64 {
    run(text, 0, initial_c)
}
pub fn is_clock(text: &str, seed: i64) -> bool {
    execute(text, seed, 0, true, true).1
}
pub fn clock_seed(text: &str) -> i64 {
    let mut seed = 1;
    while !is_clock(text, seed) {
        seed = seed.checked_add(1).unwrap();
    }
    seed
}
pub fn self_test() {
    assert_eq!(
        solve("cpy 41 a\ninc a\ninc a\ndec a\njnz a 2\ndec a", 0),
        42
    );
    assert_eq!(
        run("cpy 2 a\ntgl a\ntgl a\ntgl a\ncpy 1 a\ndec a\ndec a", 0, 0),
        3
    );
    assert_eq!(run("cpy 1 2\ninc 2\ninc a", 0, 0), 1);
    assert_eq!(
        run(
            "inc a\ntgl 9223372036854775807\ninc a\njnz 1 9223372036854775807",
            0,
            0
        ),
        2
    );
    for code in [
        "cpy 3 b\ncpy 2 d\ncpy b c\ninc a\ndec c\njnz c -2\ndec d\njnz d -5",
        "cpy 2 b\ncpy 2 d\ncpy b c\ninc b\ndec c\njnz c -2\ndec d\njnz d -5\ncpy b a",
        "cpy 3 b\ncpy 2 d\ntgl 2\ncpy b c\ninc a\ndec c\njnz c -2\ndec d\njnz d -5",
    ] {
        assert_eq!(
            execute(code, 0, 0, false, true).0,
            execute(code, 0, 0, false, false).0
        );
    }
    assert!(is_clock("out 0\nout 1\njnz 1 -2", 1));
    assert!(!is_clock("out 0\nout 1", 1));
    assert!(!is_clock("out 0\nout 1\ntgl -2\njnz 1 -3", 1));
    assert!(!is_clock("jnz 1 0", 1));
    assert!(!is_clock(
        "cpy 100 b\nout 0\nout 1\ndec b\njnz b -3\nout 0\nout 0",
        1
    ));
    assert_eq!(clock_seed("dec a\nout a\ninc a\nout a\njnz 1 -4"), 1);
    assert_eq!(clock_seed("out 0\nout 1\njnz 1 -2"), 1);
}
