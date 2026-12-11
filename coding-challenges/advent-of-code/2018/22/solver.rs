use std::cmp::Reverse;
use std::collections::{BinaryHeap, HashMap};
fn erode(
    x: i32,
    y: i32,
    depth: i64,
    target: (i32, i32),
    cache: &mut HashMap<(i32, i32), i64>,
) -> i64 {
    if let Some(&v) = cache.get(&(x, y)) {
        return v;
    }
    let geo = if (x, y) == (0, 0) || (x, y) == target {
        0
    } else if y == 0 {
        i64::from(x) * 16807
    } else if x == 0 {
        i64::from(y) * 48271
    } else {
        erode(x - 1, y, depth, target, cache) * erode(x, y - 1, depth, target, cache)
    };
    let v = (geo + depth % 20183) % 20183;
    cache.insert((x, y), v);
    v
}
pub fn solve_mode(source: &str, risk_only: bool) -> (i64, usize) {
    let lines: Vec<_> = source.trim().lines().collect();
    assert_eq!(lines.len(), 2);
    let depth: i64 = lines[0].strip_prefix("depth: ").unwrap().parse().unwrap();
    let target: Vec<i32> = lines[1]
        .strip_prefix("target: ")
        .unwrap()
        .split(',')
        .map(|s| s.parse().unwrap())
        .collect();
    assert!(depth >= 0 && target.len() == 2 && target.iter().all(|&v| v >= 0));
    let (tx, ty) = (target[0], target[1]);
    let mut cache = HashMap::new();
    let mut risk = 0;
    for y in 0..=ty {
        for x in 0..=tx {
            risk += erode(x, y, depth, (tx, ty), &mut cache) % 3;
        }
    }
    if risk_only {
        return (risk, 0);
    }
    assert_ne!(depth % 20183 % 3, 1, "Torch forbidden at endpoint");
    let mut dist = HashMap::from([((0, 0, 1), 0)]);
    let mut heap = BinaryHeap::from([Reverse((0, 0, 0, 1))]);
    while let Some(Reverse((time, x, y, tool))) = heap.pop() {
        if dist[&(x, y, tool)] != time {
            continue;
        }
        if (x, y, tool) == (tx, ty, 1) {
            return (risk, time);
        }
        let mut neighbours = vec![(
            x,
            y,
            3 - (erode(x, y, depth, (tx, ty), &mut cache) % 3) as i32 - tool,
            7,
        )];
        for (nx, ny) in [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)] {
            if nx >= 0
                && ny >= 0
                && erode(nx, ny, depth, (tx, ty), &mut cache) % 3 != i64::from(tool)
            {
                neighbours.push((nx, ny, tool, 1));
            }
        }
        for (nx, ny, nt, cost) in neighbours {
            let value = time + cost;
            if value < *dist.get(&(nx, ny, nt)).unwrap_or(&usize::MAX) {
                dist.insert((nx, ny, nt), value);
                heap.push(Reverse((value, nx, ny, nt)));
            }
        }
    }
    panic!("Unreachable target")
}
pub fn solve(source: &str) -> (i64, usize) {
    solve_mode(source, false)
}
pub fn check() {
    assert_eq!(solve_mode("depth: 1\ntarget: 0,0", true).0, 1);
    assert_eq!(solve("depth: 27\ntarget: 2,5"), (11, 9));
    assert_eq!(solve("depth: 510\ntarget: 10,10"), (114, 45));
    assert_eq!(solve("depth: 0\ntarget: 0,0"), (0, 0));
    assert_eq!(solve("depth: 2\ntarget: 1,1"), (6, 2));
}
