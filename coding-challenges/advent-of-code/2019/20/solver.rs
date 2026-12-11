use std::collections::{BTreeMap, HashSet, VecDeque};
type Matrix = Vec<Vec<i64>>;
struct Maze {
    grid: Vec<u8>,
    width: usize,
    positions: Vec<usize>,
    mates: Vec<usize>,
    inner: Vec<bool>,
}
fn neighbours(p: usize, w: usize, len: usize) -> Vec<usize> {
    let (x, y) = ((p % w) as isize, (p / w) as isize);
    [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)]
        .iter()
        .copied()
        .filter(|&(x, y)| x >= 0 && y >= 0 && x < w as isize && y < (len / w) as isize)
        .map(|(x, y)| y as usize * w + x as usize)
        .collect()
}
fn parse(text: &str) -> Maze {
    let rows: Vec<_> = text
        .trim_end_matches(['\r', '\n'])
        .lines()
        .map(|r| r.trim_end_matches('\r'))
        .collect();
    assert!(
        !rows.is_empty()
            && rows.iter().all(|r| r
                .bytes()
                .all(|c| b" #.".contains(&c) || c.is_ascii_uppercase())),
        "invalid portal maze"
    );
    let w = rows.iter().map(|r| r.len()).max().unwrap() + 2;
    let h = rows.len() + 2;
    let mut grid = vec![b' '; w * h];
    for (y, row) in rows.iter().enumerate() {
        grid[(y + 1) * w + 1..(y + 1) * w + 1 + row.len()].copy_from_slice(row.as_bytes());
    }
    let mut exterior = HashSet::from([0]);
    let mut q = VecDeque::from([0]);
    while let Some(p) = q.pop_front() {
        for p in neighbours(p, w, grid.len()) {
            if grid[p] == b' ' && exterior.insert(p) {
                q.push_back(p);
            }
        }
    }
    let mut groups: BTreeMap<[u8; 2], Vec<(usize, bool)>> = BTreeMap::new();
    let mut used = HashSet::new();
    for p in 0..grid.len() {
        if grid[p] != b'.' {
            continue;
        }
        let (x, y) = ((p % w) as isize, (p / w) as isize);
        for (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)] {
            let (ax, ay, bx, by) = (x + dx, y + dy, x + 2 * dx, y + 2 * dy);
            if ax < 0
                || ax >= w as isize
                || bx < 0
                || bx >= w as isize
                || ay < 0
                || ay >= h as isize
                || by < 0
                || by >= h as isize
            {
                continue;
            }
            let (a, b) = (
                (ay as usize) * w + ax as usize,
                (by as usize) * w + bx as usize,
            );
            if !grid[a].is_ascii_uppercase() || !grid[b].is_ascii_uppercase() {
                continue;
            }
            let label = if dx + dy > 0 {
                [grid[a], grid[b]]
            } else {
                [grid[b], grid[a]]
            };
            let (nx, ny) = (x + 3 * dx, y + 3 * dy);
            let outer = nx < 0
                || nx >= w as isize
                || ny < 0
                || ny >= h as isize
                || exterior.contains(&(ny as usize * w + nx as usize));
            groups.entry(label).or_default().push((p, outer));
            used.extend([a, b]);
        }
    }
    assert!(
        grid.iter()
            .enumerate()
            .all(|(i, c)| !c.is_ascii_uppercase() || used.contains(&i)),
        "unattached label"
    );
    for label in [*b"AA", *b"ZZ"] {
        let entries = groups.get(&label).expect("missing terminal");
        assert!(entries.len() == 1 && entries[0].1, "invalid terminal");
    }
    let mut positions = vec![groups[b"AA"][0].0, groups[b"ZZ"][0].0];
    let mut mates = vec![0, 1];
    let mut inner = vec![false, false];
    for (label, entries) in groups {
        if label == *b"AA" || label == *b"ZZ" {
            continue;
        }
        assert!(
            entries.len() == 2 && entries[0].1 != entries[1].1,
            "portal needs inner and outer entrances"
        );
        let i = positions.len();
        for (p, outer) in entries {
            positions.push(p);
            inner.push(!outer);
        }
        mates.extend([i + 1, i]);
    }
    assert_eq!(
        positions.iter().collect::<HashSet<_>>().len(),
        positions.len(),
        "overlapping entrances"
    );
    Maze {
        grid,
        width: w,
        positions,
        mates,
        inner,
    }
}
fn matrix(n: usize) -> Matrix {
    (0..n)
        .map(|i| (0..n).map(|j| if i == j { 0 } else { -1 }).collect())
        .collect()
}
fn corridors(maze: &Maze, positive: bool) -> Matrix {
    let n = maze.positions.len();
    let mut result = matrix(n);
    for (i, &start) in maze.positions.iter().enumerate() {
        if positive && i < 2 {
            continue;
        }
        let mut dist = vec![-1; maze.grid.len()];
        dist[start] = 0;
        let mut q = VecDeque::from([start]);
        while let Some(p) = q.pop_front() {
            if p != start && maze.positions.contains(&p) {
                continue;
            }
            for next in neighbours(p, maze.width, maze.grid.len()) {
                if maze.grid[next] == b'.'
                    && dist[next] < 0
                    && !(positive && maze.positions[..2].contains(&next))
                {
                    dist[next] = dist[p] + 1;
                    q.push_back(next);
                }
            }
        }
        for (j, &p) in maze.positions.iter().enumerate() {
            result[i][j] = dist[p];
        }
    }
    result
}
fn improve(d: &mut Matrix, i: usize, j: usize, value: i64) -> bool {
    if value >= 0 && (d[i][j] < 0 || value < d[i][j]) {
        d[i][j] = value;
        true
    } else {
        false
    }
}
fn close(d: &mut Matrix) {
    let n = d.len();
    for k in 0..n {
        for i in 0..n {
            for j in 0..n {
                if d[i][k] >= 0 && d[k][j] >= 0 {
                    let cost = d[i][k].checked_add(d[k][j]).unwrap();
                    improve(d, i, j, cost);
                }
            }
        }
    }
}
fn recursive(mut root: Matrix, mut positive: Matrix, mates: &[usize], inner: &[bool]) -> i64 {
    for i in 2..mates.len() {
        if !inner[i] {
            for j in 0..mates.len() {
                if i != j {
                    root[i][j] = -1;
                    root[j][i] = -1;
                }
            }
        }
    }
    loop {
        close(&mut positive);
        let mut changed = false;
        for i in 2..mates.len() {
            if inner[i] {
                for j in 2..mates.len() {
                    let d = positive[mates[i]][j];
                    if !inner[j] && d >= 0 {
                        changed = improve(&mut positive, i, mates[j], d.checked_add(2).unwrap())
                            || changed;
                    }
                }
            }
        }
        if !changed {
            break;
        }
    }
    for i in 2..mates.len() {
        if !inner[i] {
            continue;
        }
        for j in 2..mates.len() {
            let d = positive[mates[i]][j];
            if !inner[j] && d >= 0 {
                improve(&mut root, i, mates[j], d.checked_add(2).unwrap());
            }
        }
    }
    close(&mut root);
    root[0][1]
}
pub fn answer(text: &str, part2: bool) -> i64 {
    let maze = parse(text);
    let mut root = corridors(&maze, false);
    if part2 {
        return recursive(root, corridors(&maze, true), &maze.mates, &maze.inner);
    }
    for (i, &mate) in maze.mates.iter().enumerate().skip(2) {
        improve(&mut root, i, mate, 1);
    }
    close(&mut root);
    root[0][1]
}
const SAMPLE:&str="         A\n         A\n  #######.#########\n  #######.........#\n  #######.#######.#\n  #######.#######.#\n  #######.#######.#\n  #####  B    ###.#\nBC...##  C    ###.#\n  ##.##       ###.#\n  ##...DE  F  ###.#\n  #####    G  ###.#\n  #########.#####.#\nDE..#######...###.#\n  #.#########.###.#\nFG..#########.....#\n  ###########.#####\n             Z\n             Z";
pub fn checks() {
    assert_eq!(answer(SAMPLE, false), 23);
    assert_eq!(answer(SAMPLE, true), 26);
    let mut root = matrix(10);
    for (i, j) in [(0, 2), (3, 4), (5, 7), (6, 9), (8, 1)] {
        root[i][j] = 1;
        root[j][i] = 1;
    }
    let mut positive = root.clone();
    for (i, row) in positive.iter_mut().enumerate() {
        for (j, d) in row.iter_mut().enumerate() {
            if i != j && (i < 2 || j < 2) {
                *d = -1;
            }
        }
    }
    assert_eq!(
        recursive(
            root,
            positive,
            &[0, 1, 3, 2, 5, 4, 7, 6, 9, 8],
            &[false, false, true, false, true, false, true, false, true, false]
        ),
        9
    );
    let mut blocked = matrix(4);
    blocked[0][2] = 1;
    blocked[2][1] = 1;
    assert_eq!(
        recursive(
            blocked,
            matrix(4),
            &[0, 1, 3, 2],
            &[false, false, false, true]
        ),
        -1
    );
}
