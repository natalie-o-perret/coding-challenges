#[path = "../intcode.rs"]
mod intcode;
use std::collections::HashMap;
pub fn play(program: &[i64], free: bool) -> (usize, i64) {
    let mut vm = intcode::Vm::new(program);
    if free {
        vm.memory.insert(0, 2);
    }
    let mut tiles = HashMap::new();
    let mut pending = Vec::new();
    let (mut score, mut ball, mut paddle) = (0, 0, 0);
    loop {
        match vm.run() {
            intcode::Event::Halted => {
                assert!(pending.is_empty(), "Incomplete tile");
                return (tiles.values().filter(|t| **t == 2).count(), score);
            }
            intcode::Event::Blocked => {
                assert!(free && pending.is_empty(), "Unexpected joystick input");
                vm.inputs.push_back(if ball > paddle {
                    1
                } else if ball < paddle {
                    -1
                } else {
                    0
                });
            }
            intcode::Event::Output(value) => {
                pending.push(value);
                if pending.len() == 3 {
                    let (x, y, tile) = (pending[0], pending[1], pending[2]);
                    if (x, y) == (-1, 0) {
                        score = tile;
                    } else {
                        assert!(x >= 0 && y >= 0 && (0..=4).contains(&tile), "Invalid tile");
                        tiles.insert((x, y), tile);
                        if tile == 3 {
                            paddle = x;
                        }
                        if tile == 4 {
                            ball = x;
                        }
                    }
                    pending.clear();
                }
            }
            intcode::Event::Running => {}
        }
    }
}
pub fn solve(text: &str, part: u8) -> String {
    let (blocks, score) = play(&intcode::parse(text), part == 2);
    if part == 1 {
        blocks.to_string()
    } else {
        score.to_string()
    }
}
pub fn self_test() {
    assert_eq!(
        play(&[104, 0, 104, 0, 104, 2, 104, 0, 104, 0, 104, 0, 99], false),
        (0, 0)
    );
    assert_eq!(
        play(
            &[2, 50, 51, 52, 104, 2, 104, 0, 104, 4, 3, 53, 104, -1, 104, 0, 4, 53, 99],
            true
        ),
        (0, 1)
    );
}
