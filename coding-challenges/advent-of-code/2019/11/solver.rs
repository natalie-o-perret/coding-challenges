#[path = "../intcode.rs"]
mod intcode;
use std::collections::{HashMap, HashSet};
type Point = (i64, i64);
pub fn paint(program: &[i64], initial: i64) -> (HashMap<Point, i64>, HashSet<Point>) {
    let mut vm = intcode::Vm::new(program);
    let mut panels = HashMap::from([((0, 0), initial)]);
    let mut painted = HashSet::new();
    let (mut p, mut d, mut pending) = ((0, 0), 0, None);
    let directions = [(0, -1), (1, 0), (0, 1), (-1, 0)];
    loop {
        match vm.run() {
            intcode::Event::Halted => {
                assert!(pending.is_none(), "Incomplete paint pair");
                return (panels, painted);
            }
            intcode::Event::Blocked => {
                assert!(pending.is_none(), "Input during paint pair");
                vm.inputs.push_back(*panels.get(&p).unwrap_or(&0));
            }
            intcode::Event::Output(value) => {
                assert!(value == 0 || value == 1, "Invalid paint or turn");
                if let Some(colour) = pending {
                    panels.insert(p, colour);
                    painted.insert(p);
                    d = (d + if value == 1 { 1 } else { 3 }) % 4;
                    p = (p.0 + directions[d].0, p.1 + directions[d].1);
                    pending = None;
                } else {
                    pending = Some(value);
                }
            }
            intcode::Event::Running => {}
        }
    }
}
pub fn render(panels: &HashMap<Point, i64>) -> String {
    let white: HashSet<_> = panels
        .iter()
        .filter(|(_, v)| **v == 1)
        .map(|(p, _)| *p)
        .collect();
    if white.is_empty() {
        return String::new();
    }
    let (xmin, xmax, ymin, ymax) = (
        white.iter().map(|p| p.0).min().unwrap(),
        white.iter().map(|p| p.0).max().unwrap(),
        white.iter().map(|p| p.1).min().unwrap(),
        white.iter().map(|p| p.1).max().unwrap(),
    );
    (ymin..=ymax)
        .map(|y| {
            (xmin..=xmax)
                .map(|x| if white.contains(&(x, y)) { '#' } else { ' ' })
                .collect::<String>()
                .trim_end()
                .to_owned()
        })
        .collect::<Vec<_>>()
        .join("\n")
}
pub fn solve(text: &str, part: u8) -> String {
    let (panels, painted) = paint(&intcode::parse(text), i64::from(part == 2));
    if part == 1 {
        painted.len().to_string()
    } else {
        render(&panels)
    }
}
pub fn self_test() {
    let (panels, painted) = paint(&[3, 100, 104, 1, 104, 1, 3, 100, 104, 1, 104, 0, 99], 0);
    assert_eq!(painted.len(), 2);
    assert_eq!(render(&panels), "##");
    assert_eq!(render(&paint(&[104, 0, 104, 0, 99], 1).0), "");
    assert!(paint(&[99], 1).1.is_empty());
}
