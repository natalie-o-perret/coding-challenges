use std::collections::{HashMap, HashSet, VecDeque};
type Vector = [i32; 3];
type Orientation = [Vector; 3];
fn neg(v: Vector) -> Vector {
    [-v[0], -v[1], -v[2]]
}
fn fold(o: Orientation, d: usize) -> Orientation {
    let [u, v, n] = o;
    [
        [neg(n), v, u],
        [u, neg(n), v],
        [n, v, neg(u)],
        [u, n, neg(v)],
    ][d]
}
pub fn solve(s: &str, part: u8) -> String {
    let (drawing, route) = s.trim_end_matches(['\n', '\r']).split_once("\n\n").unwrap();
    let mut board = HashMap::new();
    for (y, row) in drawing.lines().enumerate() {
        for (x, c) in row.bytes().enumerate() {
            if c != b' ' {
                assert!(c == b'.' || c == b'#');
                board.insert((x as i32, y as i32), c);
            }
        }
    }
    let offset = board.keys().map(|p| p.0).min().unwrap();
    let board: HashMap<_, _> = board
        .into_iter()
        .map(|((x, y), c)| ((x - offset, y), c))
        .collect();
    let (mut x, mut y) = (
        *board
            .iter()
            .filter(|((_, y), c)| *y == 0 && **c == b'.')
            .map(|((x, _), _)| x)
            .min()
            .unwrap(),
        0,
    );
    let dirs = [(1, 0), (0, 1), (-1, 0), (0, -1)];
    let (mut side, mut orientations, mut normals) = (
        0i32,
        HashMap::<(i32, i32), Orientation>::new(),
        HashMap::<Vector, (i32, i32)>::new(),
    );
    if part == 2 {
        side = ((board.len() / 6) as f64).sqrt() as i32;
        assert!(side > 0 && side * side * 6 == board.len() as i32);
        let faces: HashSet<_> = board.keys().map(|&(x, y)| (x / side, y / side)).collect();
        let start = (x / side, y / side);
        orientations.insert(start, [[1, 0, 0], [0, 1, 0], [0, 0, 1]]);
        let mut q = VecDeque::from([start]);
        while let Some(v) = q.pop_front() {
            for (d, &(dx, dy)) in dirs.iter().enumerate() {
                let n = (v.0 + dx, v.1 + dy);
                if faces.contains(&n) {
                    let expected = fold(orientations[&v], d);
                    if let Some(old) = orientations.get(&n) {
                        assert_eq!(*old, expected);
                    } else {
                        orientations.insert(n, expected);
                        q.push_back(n);
                    }
                }
            }
        }
        for (&f, o) in &orientations {
            normals.insert(o[2], f);
        }
        assert_eq!(faces.len(), 6);
        assert_eq!(normals.len(), 6);
    }
    let bytes = route.as_bytes();
    let (mut pos, mut direction) = (0usize, 0usize);
    while pos < bytes.len() {
        match bytes[pos] {
            b'R' => {
                direction = (direction + 1) % 4;
                pos += 1;
                continue;
            }
            b'L' => {
                direction = (direction + 3) % 4;
                pos += 1;
                continue;
            }
            c => assert!(c.is_ascii_digit()),
        }
        let start = pos;
        while pos < bytes.len() && bytes[pos].is_ascii_digit() {
            pos += 1;
        }
        let count = route[start..pos].parse::<usize>().unwrap();
        for _ in 0..count {
            let (dx, dy) = dirs[direction];
            let (mut a, mut b, mut facing) = (x + dx, y + dy, direction);
            if !board.contains_key(&(a, b)) {
                if part == 1 {
                    let candidates = board
                        .keys()
                        .filter(|&&(a, b)| if dx != 0 { b == y } else { a == x });
                    let target = if dx + dy > 0 {
                        candidates.min()
                    } else {
                        candidates.max()
                    }
                    .unwrap();
                    a = target.0;
                    b = target.1;
                } else {
                    let [u, v, n] = orientations[&(x / side, y / side)];
                    let target = normals[&[u, v, neg(u), neg(v)][direction]];
                    let [tu, tv, _] = orientations[&target];
                    facing = [tu, tv, neg(tu), neg(tv)]
                        .iter()
                        .position(|&v| v == neg(n))
                        .unwrap();
                    let (mut offset, axis) = if direction % 2 == 0 {
                        (y % side, v)
                    } else {
                        (x % side, u)
                    };
                    let target_axis = if facing % 2 == 0 { tv } else { tu };
                    if axis != target_axis {
                        assert_eq!(axis, neg(target_axis));
                        offset = side - 1 - offset;
                    }
                    let (lx, ly) = [
                        (0, offset),
                        (offset, 0),
                        (side - 1, offset),
                        (offset, side - 1),
                    ][facing];
                    a = target.0 * side + lx;
                    b = target.1 * side + ly;
                }
            }
            if board[&(a, b)] == b'#' {
                break;
            }
            x = a;
            y = b;
            direction = facing;
        }
    }
    (1000 * (y + 1) + 4 * (x + offset + 1) + direction as i32).to_string()
}
