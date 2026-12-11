use std::collections::{HashMap, VecDeque};

#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Event {
    Output(i64),
    Blocked,
    Halted,
    Running,
}

#[derive(Clone)]
pub struct Vm {
    pub memory: HashMap<i64, i64>,
    pub inputs: VecDeque<i64>,
    pub halted: bool,
    ip: i64,
    base: i64,
}

pub fn parse(source: &str) -> Vec<i64> {
    source
        .trim()
        .split(',')
        .map(|s| s.trim().parse().expect("invalid Intcode word"))
        .collect()
}

impl Vm {
    pub fn new(program: &[i64]) -> Self {
        Self {
            memory: program
                .iter()
                .enumerate()
                .map(|(i, &v)| (i as i64, v))
                .collect(),
            inputs: VecDeque::new(),
            halted: false,
            ip: 0,
            base: 0,
        }
    }

    pub fn read(&self, address: i64) -> i64 {
        assert!(address >= 0, "negative Intcode address");
        self.memory.get(&address).copied().unwrap_or(0)
    }

    pub fn write(&mut self, address: i64, value: i64) {
        assert!(address >= 0, "negative Intcode address");
        self.memory.insert(address, value);
    }

    fn address(&self, instruction: i64, offset: u32, writing: bool) -> i64 {
        let raw = self.read(
            self.ip
                .checked_add(offset as i64)
                .expect("Intcode address overflow"),
        );
        let address = match instruction / 10_i64.pow(offset + 1) % 10 {
            0 => raw,
            2 => self
                .base
                .checked_add(raw)
                .expect("Intcode address overflow"),
            1 if !writing => self.ip.checked_add(offset as i64).unwrap(),
            _ => panic!("invalid Intcode parameter mode"),
        };
        assert!(address >= 0, "negative Intcode address");
        address
    }

    fn value(&self, instruction: i64, offset: u32) -> i64 {
        self.read(self.address(instruction, offset, false))
    }

    pub fn run(&mut self) -> Event {
        loop {
            let event = self.run_limited(usize::MAX);
            if event != Event::Running {
                return event;
            }
        }
    }

    pub fn run_limited(&mut self, budget: usize) -> Event {
        if self.halted {
            return Event::Halted;
        }
        for _ in 0..budget {
            let instruction = self.read(self.ip);
            assert!(instruction >= 0, "negative Intcode instruction");
            let opcode = instruction % 100;
            match opcode {
                99 => {
                    self.halted = true;
                    return Event::Halted;
                }
                1 | 2 | 7 | 8 => {
                    let a = self.value(instruction, 1);
                    let b = self.value(instruction, 2);
                    let target = self.address(instruction, 3, true);
                    let value = match opcode {
                        1 => a.checked_add(b).expect("Intcode addition overflow"),
                        2 => a.checked_mul(b).expect("Intcode multiplication overflow"),
                        7 => i64::from(a < b),
                        _ => i64::from(a == b),
                    };
                    self.write(target, value);
                    self.ip = self.ip.checked_add(4).unwrap();
                }
                3 => {
                    let target = self.address(instruction, 1, true);
                    let Some(value) = self.inputs.pop_front() else {
                        return Event::Blocked;
                    };
                    self.write(target, value);
                    self.ip = self.ip.checked_add(2).unwrap();
                }
                4 => {
                    let value = self.value(instruction, 1);
                    self.ip = self.ip.checked_add(2).unwrap();
                    return Event::Output(value);
                }
                5 | 6 => {
                    let condition = self.value(instruction, 1);
                    let target = self.value(instruction, 2);
                    if (condition != 0) == (opcode == 5) {
                        assert!(target >= 0, "negative Intcode jump");
                        self.ip = target;
                    } else {
                        self.ip = self.ip.checked_add(3).unwrap();
                    }
                }
                9 => {
                    self.base = self
                        .base
                        .checked_add(self.value(instruction, 1))
                        .expect("Intcode base overflow");
                    self.ip = self.ip.checked_add(2).unwrap();
                }
                _ => panic!("invalid Intcode opcode {}", opcode),
            }
        }
        Event::Running
    }
}

pub fn execute(program: &[i64], inputs: &[i64]) -> Vec<i64> {
    let mut vm = Vm::new(program);
    vm.inputs.extend(inputs.iter().copied());
    let mut outputs = Vec::new();
    loop {
        match vm.run() {
            Event::Output(v) => outputs.push(v),
            Event::Halted => return outputs,
            _ => panic!("Intcode requested more input"),
        }
    }
}

pub fn self_test() {
    let compare = parse("3,21,1008,21,8,20,1005,20,22,107,8,21,20,1006,20,31,1106,0,36,98,0,0,1002,21,125,20,4,20,1105,1,46,104,999,1105,1,46,1101,1000,1,20,4,20,1105,1,46,98,99");
    for (input, expected) in [(7, 999), (8, 1000), (9, 1001)] {
        assert_eq!(execute(&compare, &[input]), [expected]);
    }
    let mut queued = Vm::new(&[3, 0, 3, 1, 4, 0, 4, 1, 99]);
    queued.inputs.extend([42, 9]);
    let mut copied = queued.clone();
    assert_eq!(queued.run(), Event::Output(42));
    assert_eq!(copied.run(), Event::Output(42));
    assert_eq!(queued.run(), Event::Output(9));
    assert_eq!(copied.run(), Event::Output(9));
    let quine = parse("109,1,204,-1,1001,100,1,100,1008,100,16,101,1006,101,0,99");
    assert_eq!(execute(&quine, &[]), quine);
    assert_eq!(
        execute(&parse("1102,34915192,34915192,7,4,7,99,0"), &[]),
        [1219070632396864]
    );
    let mut vm = Vm::new(&parse("109,1000000000,203,7,204,7,99"));
    assert_eq!(vm.run(), Event::Blocked);
    let mut branch = vm.clone();
    vm.inputs.push_back(42);
    branch.inputs.push_back(9);
    assert_eq!(vm.run(), Event::Output(42));
    assert_eq!(branch.run(), Event::Output(9));
    assert_eq!(vm.run(), Event::Halted);
    assert_eq!(vm.run(), Event::Halted);
    assert_eq!(execute(&[4, 1000000000, 99], &[]), [0]);
    assert_eq!(Vm::new(&[1105, 1, 0]).run_limited(10), Event::Running);
}
