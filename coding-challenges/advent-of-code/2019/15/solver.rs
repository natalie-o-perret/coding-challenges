#[path = "../intcode.rs"]
mod intcode;
use std::collections::{HashMap, HashSet, VecDeque};
type Point = (i64, i64);
const DIRECTIONS: [Point; 4] = [(0, -1), (0, 1), (-1, 0), (1, 0)];
fn move_droid(vm: &intcode::Vm, command: i64) -> (intcode::Vm, i64) {
    let mut vm = vm.clone();
    vm.inputs.push_back(command);
    let status = match vm.run() {
        intcode::Event::Output(n) if (0..=2).contains(&n) => n,
        _ => panic!("Invalid droid response"),
    };
    assert!(
        matches!(vm.run(), intcode::Event::Blocked),
        "Droid did not wait for command"
    );
    (vm, status)
}
pub fn explore(program: &[i64]) -> (HashMap<Point, i64>, Point, usize) {
    let mut tiles = HashMap::from([((0, 0), 1)]);
    let mut queue = VecDeque::from([((0, 0), intcode::Vm::new(program), 0)]);
    let mut oxygen = None;
    while let Some(((x, y), vm, steps)) = queue.pop_front() {
        for (k, (dx, dy)) in DIRECTIONS.iter().enumerate() {
            let p = (x + dx, y + dy);
            if tiles.contains_key(&p) {
                continue;
            }
            let (next, status) = move_droid(&vm, k as i64 + 1);
            tiles.insert(p, status);
            if status != 0 {
                queue.push_back((p, next, steps + 1));
            }
            if status == 2 {
                assert!(oxygen.is_none(), "Multiple oxygen systems");
                oxygen = Some((p, steps + 1));
            }
        }
    }
    let (p, distance) = oxygen.expect("No oxygen system");
    (tiles, p, distance)
}
pub fn fill(tiles: &HashMap<Point, i64>, oxygen: Point) -> usize {
    let mut queue = VecDeque::from([(oxygen, 0)]);
    let mut seen = HashSet::from([oxygen]);
    let mut longest = 0;
    while let Some(((x, y), steps)) = queue.pop_front() {
        longest = longest.max(steps);
        for (dx, dy) in DIRECTIONS {
            let p = (x + dx, y + dy);
            if *tiles.get(&p).unwrap_or(&0) != 0 && seen.insert(p) {
                queue.push_back((p, steps + 1));
            }
        }
    }
    longest
}
pub fn solve(text: &str, part: u8) -> String {
    let (tiles, oxygen, distance) = explore(&intcode::parse(text));
    (if part == 1 {
        distance
    } else {
        fill(&tiles, oxygen)
    })
    .to_string()
}
pub fn self_test() {
    let (tiles, oxygen, distance) = explore(&[
        3, 200, 1008, 201, 0, 202, 1005, 202, 21, 1008, 200, 2, 202, 1005, 202, 42, 104, 0, 1105,
        1, 0, 1008, 200, 1, 202, 1005, 202, 33, 104, 0, 1105, 1, 0, 1101, 1, 0, 201, 104, 2, 1105,
        1, 0, 1101, 0, 0, 201, 104, 1, 1105, 1, 0,
    ]);
    assert_eq!(distance, 1);
    assert_eq!(oxygen, (0, -1));
    assert_eq!(tiles.len(), 8);
    assert_eq!(fill(&tiles, oxygen), 1);
}
