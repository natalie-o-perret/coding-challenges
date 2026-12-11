#[path = "../intcode.rs"]
mod intcode;
fn signal(program: &[i64], phases: &[i64], feedback: bool) -> i64 {
    if !feedback {
        return phases.iter().fold(0, |value, &phase| {
            *intcode::execute(program, &[phase, value])
                .last()
                .expect("no output")
        });
    }
    let mut machines: Vec<_> = phases
        .iter()
        .map(|&phase| {
            let mut vm = intcode::Vm::new(program);
            vm.inputs.push_back(phase);
            vm
        })
        .collect();
    machines[0].inputs.push_back(0);
    let mut last = None;
    while !machines[4].halted {
        let mut progress = false;
        for i in 0..5 {
            if machines[i].halted {
                continue;
            }
            match machines[i].run() {
                intcode::Event::Output(value) => {
                    machines[(i + 1) % 5].inputs.push_back(value);
                    if i == 4 {
                        last = Some(value);
                    }
                    progress = true;
                }
                intcode::Event::Halted => progress = true,
                intcode::Event::Blocked | intcode::Event::Running => (),
            }
        }
        assert!(progress || machines[4].halted, "amplifier deadlock");
    }
    last.expect("no feedback output")
}
fn permutations(program: &[i64], phases: &mut [i64], index: usize, feedback: bool, best: &mut i64) {
    if index == phases.len() {
        *best = (*best).max(signal(program, phases, feedback));
        return;
    }
    for i in index..phases.len() {
        phases.swap(index, i);
        permutations(program, phases, index + 1, feedback, best);
        phases.swap(index, i);
    }
}
pub fn solve(text: &str, part: u8) -> i64 {
    let mut phases = if part == 1 {
        [0, 1, 2, 3, 4]
    } else {
        [5, 6, 7, 8, 9]
    };
    let mut best = i64::MIN;
    permutations(&intcode::parse(text), &mut phases, 0, part == 2, &mut best);
    best
}
pub fn check() -> bool {
    solve("3,15,3,16,1002,16,10,16,1,16,15,15,4,15,99,0,0", 1) == 43210
        && solve(
            "3,26,1001,26,-4,26,3,27,1002,27,2,27,1,27,26,27,4,27,1001,28,-1,28,1005,28,6,99,0,0,5",
            2,
        ) == 139629729
}
