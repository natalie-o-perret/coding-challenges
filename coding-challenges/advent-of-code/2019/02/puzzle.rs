#[path = "../intcode.rs"]
mod intcode;
pub fn alarm(program: &[i64], noun: i64, verb: i64) -> i64 {
    let mut vm = intcode::Vm::new(program);
    vm.memory.insert(1, noun);
    vm.memory.insert(2, verb);
    loop {
        match vm.run() {
            intcode::Event::Halted => return *vm.memory.get(&0).unwrap_or(&0),
            intcode::Event::Blocked => panic!("unexpected input"),
            intcode::Event::Output(_) | intcode::Event::Running => (),
        }
    }
}
pub fn search(program: &[i64], target: i64) -> i64 {
    for noun in 0..100 {
        for verb in 0..100 {
            if alarm(program, noun, verb) == target {
                return 100 * noun + verb;
            }
        }
    }
    panic!("no noun and verb")
}
pub fn solve(text: &str, part: u8) -> i64 {
    let p = intcode::parse(text);
    if part == 1 {
        alarm(&p, 12, 2)
    } else {
        search(&p, 19690720)
    }
}
pub fn check() -> bool {
    alarm(&[1, 0, 0, 0, 99], 0, 0) == 2 && search(&[1, 0, 0, 0, 99], 2) == 0
}
