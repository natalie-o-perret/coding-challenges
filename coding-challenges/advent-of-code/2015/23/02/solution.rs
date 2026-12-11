use std::fs;

enum Instruction {
    Hlf(usize),
    Tpl(usize),
    Inc(usize),
    Jmp(i64),
    Jie(usize, i64),
    Jio(usize, i64),
}

fn register(name: &str) -> usize {
    match name {
        "a" => 0,
        "b" => 1,
        _ => panic!("Invalid register"),
    }
}

// shortcut: registers fit u64 for this puzzle, use bignums for wider programs.
fn execute(source: &str, initial_a: u64) -> [u64; 2] {
    let program: Vec<_> = source
        .lines()
        .filter(|s| !s.trim().is_empty())
        .map(|line| {
            let line = line.replace(',', " ");
            let parts: Vec<_> = line.split_whitespace().collect();
            match parts.as_slice() {
                ["hlf", r] => Instruction::Hlf(register(r)),
                ["tpl", r] => Instruction::Tpl(register(r)),
                ["inc", r] => Instruction::Inc(register(r)),
                ["jmp", offset] => Instruction::Jmp(offset.parse().expect("Invalid offset")),
                ["jie", r, offset] => {
                    Instruction::Jie(register(r), offset.parse().expect("Invalid offset"))
                }
                ["jio", r, offset] => {
                    Instruction::Jio(register(r), offset.parse().expect("Invalid offset"))
                }
                _ => panic!("Invalid instruction"),
            }
        })
        .collect();
    let mut registers = [initial_a, 0];
    let mut ip: i64 = 0;
    while ip >= 0 && (ip as usize) < program.len() {
        let mut step = 1;
        match program[ip as usize] {
            Instruction::Hlf(r) => registers[r] /= 2,
            Instruction::Tpl(r) => {
                registers[r] = registers[r].checked_mul(3).expect("Register overflow")
            }
            Instruction::Inc(r) => {
                registers[r] = registers[r].checked_add(1).expect("Register overflow")
            }
            Instruction::Jmp(offset) => step = offset,
            Instruction::Jie(r, offset) if registers[r] % 2 == 0 => step = offset,
            Instruction::Jio(r, offset) if registers[r] == 1 => step = offset,
            _ => (),
        }
        ip = ip.checked_add(step).expect("Instruction pointer overflow");
    }
    registers
}

fn main() {
    assert_eq!(execute("inc a\njio a, +2\ntpl a\ninc a\n", 0), [2, 0]);
    assert_eq!(
        execute("inc a\ntpl a\ninc a\nhlf a\njio a, +2\njmp -2\ninc b\n", 0),
        [1, 1]
    );
    assert_eq!(execute("jie a, +2\ninc b\ninc b\n", 0), [0, 1]);
    assert_eq!(execute("jie a, +2\ninc b\ninc b\n", 1), [1, 2]);
    assert_eq!(execute("jmp -1\ninc b\n", 0), [0, 0]);
    assert_eq!(execute("jio a, +2\ninc b\ninc b\n", 0), [0, 2]);
    assert_eq!(execute("jio a, +2\ninc b\ninc b\n", 1), [1, 1]);
    println!(
        "Rust: {}",
        execute(
            &fs::read_to_string("../input.txt").expect("Cannot read input"),
            1
        )[1]
    );
}
