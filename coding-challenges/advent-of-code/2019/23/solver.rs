#[path = "../intcode.rs"]
mod intcode;
pub fn network(program: &[i64], part2: bool, count: usize) -> i64 {
    assert!(count > 0);
    let mut machines: Vec<_> = (0..count)
        .map(|i| {
            let mut vm = intcode::Vm::new(program);
            vm.inputs.push_back(i as i64);
            vm
        })
        .collect();
    let mut buffers = vec![Vec::new(); count];
    let (mut nat, mut last_y) = (None, None);
    loop {
        let mut activity = false;
        for i in 0..count {
            activity |= !machines[i].inputs.is_empty();
            let mut fed_idle = false;
            loop {
                match machines[i].run() {
                    intcode::Event::Output(v) => {
                        activity = true;
                        buffers[i].push(v);
                        if buffers[i].len() == 3 {
                            let (target, x, y) = (buffers[i][0], buffers[i][1], buffers[i][2]);
                            buffers[i].clear();
                            if target == 255 {
                                if !part2 {
                                    return y;
                                }
                                nat = Some((x, y));
                            } else {
                                assert!(
                                    target >= 0 && (target as usize) < count,
                                    "invalid packet address"
                                );
                                machines[target as usize].inputs.extend([x, y]);
                            }
                        }
                    }
                    intcode::Event::Blocked => {
                        if fed_idle {
                            break;
                        }
                        machines[i].inputs.push_back(-1);
                        fed_idle = true;
                    }
                    intcode::Event::Halted => panic!("NIC halted"),
                    intcode::Event::Running => (),
                }
            }
        }
        if !activity
            && machines.iter().all(|m| m.inputs.is_empty())
            && buffers.iter().all(|b| b.is_empty())
        {
            if let Some((x, y)) = nat {
                machines[0].inputs.extend([x, y]);
                if last_y == Some(y) {
                    return y;
                }
                last_y = Some(y);
            }
        }
    }
}
pub fn answer(text: &str, part2: bool) -> i64 {
    network(&intcode::parse(text), part2, 50)
}
pub fn checks() {
    intcode::self_test();
    let p=intcode::parse("3,100,104,255,4,100,4,100,3,101,1008,101,-1,102,1005,102,8,3,103,104,255,1001,101,1,101,4,101,4,103,1105,1,8");
    assert_eq!(network(&p, false, 2), 0);
    assert_eq!(network(&p, true, 2), 1);
    assert_eq!(network(&p, true, 1), 0);
}
