use std::collections::VecDeque;

#[derive(Clone, Copy, PartialEq)]
enum Operand {
    Register(usize),
    Literal(i64),
}
#[derive(Clone, Copy, PartialEq)]
enum Op {
    Snd,
    Rcv,
    Set,
    Add,
    Sub,
    Mul,
    Mod,
    Jgz,
    Jnz,
}
#[derive(Clone, Copy)]
struct Instruction {
    op: Op,
    x: Operand,
    y: Operand,
}

fn operand(token: &str) -> Operand {
    let bytes = token.as_bytes();
    if bytes.len() == 1 && bytes[0].is_ascii_lowercase() {
        return Operand::Register((bytes[0] - b'a') as usize);
    }
    let digits = token.strip_prefix(['+', '-']).unwrap_or(token);
    assert!(
        !digits.is_empty() && digits.bytes().all(|b| b.is_ascii_digit()),
        "Invalid operand"
    );
    Operand::Literal(token.parse().expect("Operand outside i64"))
}

fn parse(source: &str) -> Vec<Instruction> {
    source
        .lines()
        .filter(|line| !line.trim().is_empty())
        .map(|line| {
            let parts: Vec<_> = line.split_whitespace().collect();
            let op = match parts[0] {
                "snd" => Op::Snd,
                "rcv" => Op::Rcv,
                "set" => Op::Set,
                "add" => Op::Add,
                "sub" => Op::Sub,
                "mul" => Op::Mul,
                "mod" => Op::Mod,
                "jgz" => Op::Jgz,
                "jnz" => Op::Jnz,
                _ => panic!("Invalid instruction"),
            };
            let unary = matches!(op, Op::Snd | Op::Rcv);
            assert_eq!(
                parts.len(),
                if unary { 2 } else { 3 },
                "Invalid instruction arity"
            );
            let x = operand(parts[1]);
            if matches!(op, Op::Set | Op::Add | Op::Sub | Op::Mul | Op::Mod) {
                assert!(
                    matches!(x, Operand::Register(_)),
                    "Destination must be a register"
                );
            }
            Instruction {
                op,
                x,
                y: if unary {
                    Operand::Literal(0)
                } else {
                    operand(parts[2])
                },
            }
        })
        .collect()
}

fn value(arg: Operand, registers: &[i64; 26]) -> i64 {
    match arg {
        Operand::Register(r) => registers[r],
        Operand::Literal(n) => n,
    }
}

fn advance(ins: Instruction, registers: &mut [i64; 26], ip: i64) -> i64 {
    let a = value(ins.x, registers);
    let b = value(ins.y, registers);
    let result = match ins.op {
        Op::Set => Some(b),
        Op::Add => Some(a.checked_add(b).expect("Register overflow")),
        Op::Sub => Some(a.checked_sub(b).expect("Register overflow")),
        Op::Mul => Some(a.checked_mul(b).expect("Register overflow")),
        Op::Mod => {
            assert_ne!(b, 0, "Modulo by zero");
            Some(if a == i64::MIN && b == -1 { 0 } else { a % b })
        }
        Op::Jgz | Op::Jnz => None,
        _ => panic!("Unexpected message instruction"),
    };
    if let Some(n) = result {
        if let Operand::Register(r) = ins.x {
            registers[r] = n;
        }
    }
    let jump = matches!(ins.op, Op::Jgz) && a > 0 || matches!(ins.op, Op::Jnz) && a != 0;
    ip.checked_add(if jump { b } else { 1 })
        .expect("Instruction pointer overflow")
}

pub fn recover(source: &str) -> i64 {
    let program = parse(source);
    let mut registers = [0; 26];
    let (mut ip, mut sound) = (0i64, None);
    while ip >= 0 && (ip as usize) < program.len() {
        let ins = program[ip as usize];
        match ins.op {
            Op::Snd => {
                sound = Some(value(ins.x, &registers));
                ip = ip.checked_add(1).unwrap();
            }
            Op::Rcv => {
                if value(ins.x, &registers) != 0 {
                    return sound.expect("Recovery before sound");
                }
                ip = ip.checked_add(1).unwrap();
            }
            _ => ip = advance(ins, &mut registers, ip),
        }
    }
    panic!("Program terminated without recovery")
}

pub fn duet(source: &str) -> i64 {
    let program = parse(source);
    assert!(
        program
            .iter()
            .all(|ins| !matches!(ins.op, Op::Rcv) || matches!(ins.x, Operand::Register(_))),
        "Receive destination must be a register"
    );
    let mut registers = [[0; 26]; 2];
    registers[1][(b'p' - b'a') as usize] = 1;
    let mut queues = [VecDeque::new(), VecDeque::new()];
    let (mut ips, mut sent) = ([0i64; 2], [0i64; 2]);
    loop {
        let mut progress = false;
        for p in 0..2 {
            let ip = ips[p];
            if ip < 0 || ip as usize >= program.len() {
                continue;
            }
            let ins = program[ip as usize];
            match ins.op {
                Op::Rcv => {
                    let Some(message) = queues[p].pop_front() else {
                        continue;
                    };
                    if let Operand::Register(r) = ins.x {
                        registers[p][r] = message;
                    }
                    ips[p] = ip.checked_add(1).unwrap();
                }
                Op::Snd => {
                    queues[1 - p].push_back(value(ins.x, &registers[p]));
                    sent[p] = sent[p].checked_add(1).expect("Send count overflow");
                    ips[p] = ip.checked_add(1).unwrap();
                }
                _ => ips[p] = advance(ins, &mut registers[p], ip),
            }
            progress = true;
        }
        if !progress {
            return sent[1];
        }
    }
}

fn execute(program: &[Instruction], initial: i64) -> (i64, i64) {
    assert!(
        !program.iter().any(|i| matches!(i.op, Op::Snd | Op::Rcv)),
        "Message instruction in coprocessor"
    );
    let mut registers = [0; 26];
    registers[0] = initial;
    let (mut ip, mut count) = (0i64, 0i64);
    while ip >= 0 && (ip as usize) < program.len() {
        let ins = program[ip as usize];
        if matches!(ins.op, Op::Mul) {
            count = count.checked_add(1).unwrap();
        }
        ip = advance(ins, &mut registers, ip);
    }
    (count, registers[(b'h' - b'a') as usize])
}

pub fn mul_count(source: &str) -> i64 {
    execute(&parse(source), 0).0
}

const TEMPLATE: &str = "set b 0
set c b
jnz a 2
jnz 1 5
mul b 0
sub b 0
set c b
sub c 0
set f 1
set d 2
set e 2
set g d
mul g e
sub g b
jnz g 2
set f 0
sub e -1
set g e
sub g b
jnz g -8
sub d -1
set g d
sub g b
jnz g -13
jnz f 2
sub h -1
set g b
sub g c
jnz g 2
jnz 1 3
sub b 0
jnz 1 -23";

fn composite(n: i64) -> bool {
    let mut d = 2;
    while d <= n / d {
        if n % d == 0 {
            return true;
        }
        d += 1;
    }
    false
}

pub fn coprocessor(source: &str) -> i64 {
    let program = parse(source);
    let template = parse(TEMPLATE);
    let matches = program.len() == template.len()
        && program
            .iter()
            .zip(template.iter())
            .enumerate()
            .all(|(i, (ins, expected))| {
                ins.op == expected.op
                    && ins.x == expected.x
                    && if [0, 4, 5, 7, 30].contains(&i) {
                        matches!(ins.y, Operand::Literal(_))
                    } else {
                        ins.y == expected.y
                    }
            });
    // Negation can overflow even when the program exits before the increment.
    if matches && program[30].y != Operand::Literal(i64::MIN) {
        let literal = |i: usize| match program[i].y {
            Operand::Literal(n) => n,
            _ => unreachable!(),
        };
        let start = literal(0)
            .checked_mul(literal(4))
            .and_then(|n| n.checked_sub(literal(5)))
            .expect("Register overflow");
        let end = start.checked_sub(literal(7)).expect("Register overflow");
        let step = literal(30).checked_neg().expect("Register overflow");
        // The entire template and terminating bounds prove the factor-loop rewrite.
        if start >= 3 && end >= start && step > 0 && (end - start) % step == 0 {
            let (mut n, mut count) = (start, 0i64);
            loop {
                if composite(n) {
                    count = count.checked_add(1).unwrap();
                }
                if n == end {
                    return count;
                }
                n = n.checked_add(step).expect("Register overflow");
            }
        }
    }
    execute(&program, 1).1
}
