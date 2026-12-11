use std::collections::{HashMap, HashSet};
use std::fs;

#[derive(Clone, Debug)]
struct Cart {
    x: i32,
    y: i32,
    d: usize,
    turn: usize,
    alive: bool,
}

fn solve(source: &str, last: bool) -> String {
    let mut tracks = HashMap::new();
    let mut carts = Vec::new();
    for (y, line) in source.lines().enumerate() {
        for (x, mut ch) in line.chars().enumerate() {
            if let Some(d) = "^>v<".find(ch) {
                carts.push(Cart {
                    x: x.try_into().unwrap(),
                    y: y.try_into().unwrap(),
                    d,
                    turn: 0,
                    alive: true,
                });
                ch = if d % 2 == 0 { '|' } else { '-' };
            }
            assert!(" -|/\\+".contains(ch), "invalid track");
            if ch != ' ' {
                tracks.insert((i32::try_from(x).unwrap(), i32::try_from(y).unwrap()), ch);
            }
        }
    }
    assert!(!carts.is_empty(), "no carts");
    let mut seen = HashSet::new();
    loop {
        let mut order: Vec<usize> = (0..carts.len()).filter(|&i| carts[i].alive).collect();
        order.sort_by_key(|&i| (carts[i].y, carts[i].x));
        if last && order.len() == 1 {
            let c = &carts[order[0]];
            return format!("{},{}", c.x, c.y);
        }
        assert!(!order.is_empty(), "no surviving cart");
        let state: Vec<_> = order
            .iter()
            .map(|&i| {
                let c = &carts[i];
                (c.x, c.y, c.d, c.turn)
            })
            .collect();
        assert!(seen.insert(state), "no terminating collision");
        let mut occupied: HashMap<_, _> = order
            .iter()
            .map(|&i| ((carts[i].x, carts[i].y), i))
            .collect();
        for i in order {
            if !carts[i].alive {
                continue;
            }
            let c = &mut carts[i];
            occupied.remove(&(c.x, c.y));
            let (dx, dy) = [(0, -1), (1, 0), (0, 1), (-1, 0)][c.d];
            c.x += dx;
            c.y += dy;
            let p = (c.x, c.y);
            let track = *tracks.get(&p).expect("cart left track");
            if let Some(other) = occupied.remove(&p) {
                c.alive = false;
                carts[other].alive = false;
                if !last {
                    return format!("{},{}", p.0, p.1);
                }
                continue;
            }
            match track {
                '/' => c.d ^= 1,
                '\\' => c.d = 3 - c.d,
                '+' => {
                    c.d = (c.d + c.turn + 3) % 4;
                    c.turn = (c.turn + 1) % 3;
                }
                _ => (),
            }
            occupied.insert(p, i);
        }
    }
}

fn main() {
    let sample = "/>-<\\\n|   |\n| /<+-\\\n| | | v\n\\>+</ |\n  |   ^\n  \\<->/";
    assert_eq!(solve(sample, false), "2,0");
    assert_eq!(solve(sample, true), "6,4");
    assert_eq!(solve("><", false), "1,0");
    assert_eq!(solve(">><", true), "1,0");
    println!(
        "Rust: {}",
        solve(&fs::read_to_string("../input.txt").unwrap(), false)
    );
}
