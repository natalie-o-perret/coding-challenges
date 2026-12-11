use num_bigint::BigInt;
use num_rational::BigRational as Rat;
use num_traits::{Signed, Zero};
use std::cmp::Reverse;
use std::collections::{BTreeMap, BTreeSet, BinaryHeap, HashMap, HashSet, VecDeque};

type P = (i32, i32);
const DIRS: [P; 4] = [(1, 0), (0, 1), (-1, 0), (0, -1)];
fn add(a: P, b: P) -> P {
    (a.0 + b.0, a.1 + b.1)
}
fn nums(s: &str) -> Vec<i128> {
    let bytes = s.as_bytes();
    let mut out = vec![];
    let mut i = 0;
    while i < bytes.len() {
        if bytes[i].is_ascii_digit()
            || (bytes[i] == b'-' && i + 1 < bytes.len() && bytes[i + 1].is_ascii_digit())
        {
            let start = i;
            i += 1;
            while i < bytes.len() && bytes[i].is_ascii_digit() {
                i += 1;
            }
            out.push(s[start..i].parse().unwrap());
        } else {
            i += 1;
        }
    }
    out
}
fn grid(s: &str) -> Vec<Vec<u8>> {
    let g: Vec<_> = s.lines().map(|l| l.as_bytes().to_vec()).collect();
    assert!(!g.is_empty() && !g[0].is_empty() && g.iter().all(|r| r.len() == g[0].len()));
    g
}
pub fn solve(day: usize, part: usize, input: &str) -> String {
    let text = input.replace("\r\n", "\n");
    let s = text.trim_matches('\n');
    match day {
        1 => calibration(s, part).to_string(),
        2 => cubes(s, part).to_string(),
        3 => schematic(s, part).to_string(),
        4 => cards(s, part).to_string(),
        5 => almanac(s, part).to_string(),
        6 => races(s, part).to_string(),
        7 => camel(s, part).to_string(),
        8 => desert(s, part).to_string(),
        9 => history(s, part).to_string(),
        10 => pipes(s, part).to_string(),
        11 => galaxies(s, part).to_string(),
        12 => springs(s, part).to_string(),
        13 => mirrors(s, part).to_string(),
        14 => rocks(s, part).to_string(),
        15 => lenses(s, part).to_string(),
        16 => beams(s, part).to_string(),
        17 => crucible(s, part).to_string(),
        18 => lagoon(s, part).to_string(),
        19 => workflows(s, part).to_string(),
        20 => pulses(s, part).to_string(),
        21 => garden(s, if part == 1 { 64 } else { 26501365 }, part == 2).to_string(),
        22 => bricks(s, part).to_string(),
        23 => hike(s, part).to_string(),
        24 => {
            if part == 1 {
                intersections(s, 200000000000000, 400000000000000).to_string()
            } else {
                rock(s).to_string()
            }
        }
        25 => {
            assert_eq!(part, 1);
            cut(s).to_string()
        }
        _ => panic!("invalid day"),
    }
}
pub fn check(day: usize, part: usize) {
    let fs: serde_json::Value =
        serde_json::from_str(&std::fs::read_to_string("../../examples.json").unwrap()).unwrap();
    let f = fs
        .as_array()
        .unwrap()
        .iter()
        .find(|f| f["day"].as_u64() == Some(day as u64))
        .unwrap();
    assert_eq!(
        solve(day, part, f["input"].as_str().unwrap()),
        f["answers"][part - 1].to_string()
    );
    if day == 21 {
        assert_eq!(garden("S.#\n#..\n.#.", 201, true), 202);
        assert_eq!(garden("###\n#S#\n###", 202, true), 0);
    }
}
fn calibration(s: &str, part: usize) -> i128 {
    let words = [
        "zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine",
    ];
    s.lines()
        .map(|line| {
            let mut ds = vec![];
            for (i, c) in line.char_indices() {
                if c.is_ascii_digit() {
                    ds.push(c.to_digit(10).unwrap());
                } else if part == 2 {
                    for (n, w) in words.iter().enumerate() {
                        if n > 0 && line[i..].starts_with(w) {
                            ds.push(n as u32);
                        }
                    }
                }
            }
            assert!(!ds.is_empty());
            i128::from(10 * ds[0] + ds[ds.len() - 1])
        })
        .sum()
}
fn cubes(s: &str, part: usize) -> i128 {
    s.lines()
        .map(|l| {
            let (label, raw) = l.split_once(':').unwrap();
            let mut mx = [0; 3];
            for draw in raw.split(';') {
                let mut counts = [0; 3];
                for item in draw.split(',') {
                    let f: Vec<_> = item.split_whitespace().collect();
                    let n: i128 = f[0].parse().unwrap();
                    assert!(n >= 0);
                    let c = ["red", "green", "blue"]
                        .iter()
                        .position(|v| *v == f[1])
                        .unwrap();
                    counts[c] += n;
                }
                for c in 0..3 {
                    mx[c] = mx[c].max(counts[c]);
                }
            }
            if part == 1 {
                if (0..3).all(|c| mx[c] <= [12, 13, 14][c]) {
                    nums(label)[0]
                } else {
                    0
                }
            } else {
                mx.iter().product()
            }
        })
        .sum()
}
fn schematic(s: &str, part: usize) -> i128 {
    let g = grid(s);
    let (h, w) = (g.len(), g[0].len());
    let mut adj: HashMap<P, Vec<i128>> = HashMap::new();
    let mut total = 0;
    for y in 0..h {
        let mut x = 0;
        while x < w {
            if !g[y][x].is_ascii_digit() {
                x += 1;
                continue;
            }
            let start = x;
            while x < w && g[y][x].is_ascii_digit() {
                x += 1;
            }
            let n: i128 = std::str::from_utf8(&g[y][start..x])
                .unwrap()
                .parse()
                .unwrap();
            let mut symbols = HashSet::new();
            for yy in y.saturating_sub(1)..(y + 2).min(h) {
                for xx in start.saturating_sub(1)..(x + 1).min(w) {
                    if g[yy][xx] != b'.' && !g[yy][xx].is_ascii_digit() {
                        symbols.insert((xx as i32, yy as i32));
                    }
                }
            }
            if !symbols.is_empty() {
                total += n;
            }
            for p in symbols {
                adj.entry(p).or_default().push(n);
            }
        }
    }
    if part == 1 {
        total
    } else {
        adj.iter()
            .filter(|((x, y), ns)| g[*y as usize][*x as usize] == b'*' && ns.len() == 2)
            .map(|(_, ns)| ns[0] * ns[1])
            .sum()
    }
}
fn cards(s: &str, part: usize) -> i128 {
    let ls: Vec<_> = s.lines().collect();
    let mut copies = vec![1; ls.len()];
    let mut total = 0;
    for (i, line) in ls.iter().enumerate() {
        let (a, b) = line.split_once(':').unwrap().1.split_once('|').unwrap();
        let left: HashSet<_> = nums(a).into_iter().collect();
        let right: HashSet<_> = nums(b).into_iter().collect();
        let n = left.intersection(&right).count();
        if n > 0 {
            total += 1i128.checked_shl((n - 1) as u32).unwrap();
        }
        for j in i + 1..(i + n + 1).min(ls.len()) {
            copies[j] += copies[i];
        }
    }
    if part == 1 {
        total
    } else {
        copies.iter().sum()
    }
}
fn almanac(s: &str, part: usize) -> i128 {
    let blocks: Vec<_> = s.split("\n\n").collect();
    let seeds = nums(blocks[0]);
    assert!(part == 1 || seeds.len() % 2 == 0);
    let mut ranges = if part == 1 {
        seeds.iter().map(|n| (*n, *n + 1)).collect::<Vec<_>>()
    } else {
        seeds
            .chunks_exact(2)
            .filter(|v| v[1] > 0)
            .map(|v| (v[0], v[0] + v[1]))
            .collect()
    };
    for block in &blocks[1..] {
        let rules: Vec<_> = block.lines().skip(1).map(nums).collect();
        let mut result = vec![];
        for range in ranges {
            let mut pending = vec![range];
            for r in &rules {
                assert!(r.len() == 3 && r[2] >= 0);
                let mut rest = vec![];
                for (a, b) in pending {
                    let (x, y) = (a.max(r[1]), b.min(r[1] + r[2]));
                    if x >= y {
                        rest.push((a, b));
                    } else {
                        result.push((x + r[0] - r[1], y + r[0] - r[1]));
                        if a < x {
                            rest.push((a, x));
                        }
                        if y < b {
                            rest.push((y, b));
                        }
                    }
                }
                pending = rest;
            }
            result.extend(pending);
        }
        ranges = result;
    }
    ranges.iter().map(|r| r.0).min().unwrap()
}
fn races(s: &str, part: usize) -> BigInt {
    let values: Vec<Vec<BigInt>> = s
        .lines()
        .map(|l| {
            if part == 1 {
                nums(l).into_iter().map(BigInt::from).collect()
            } else {
                vec![
                    l.bytes()
                        .filter(u8::is_ascii_digit)
                        .map(char::from)
                        .collect::<String>()
                        .parse()
                        .unwrap(),
                ]
            }
        })
        .collect();
    assert!(values.len() == 2 && values[0].len() == values[1].len());
    values[0]
        .iter()
        .zip(&values[1])
        .map(|(t, d)| {
            let (mut lo, mut hi) = (BigInt::zero(), t / 2i32 + 1i32);
            while lo < hi {
                let mid = (&lo + &hi) / 2i32;
                if &mid * (t - &mid) > *d {
                    hi = mid;
                } else {
                    lo = mid + 1i32;
                }
            }
            (t - lo * 2i32 + 1i32).max(BigInt::zero())
        })
        .product()
}
fn camel(s: &str, part: usize) -> i128 {
    let order = if part == 1 {
        b"23456789TJQKA"
    } else {
        b"J23456789TQKA"
    };
    let mut hands = vec![];
    for line in s.lines() {
        let f: Vec<_> = line.split_whitespace().collect();
        assert_eq!(f[0].len(), 5);
        let mut counts = HashMap::new();
        for c in f[0].bytes() {
            *counts.entry(c).or_insert(0) += 1;
        }
        let jokers = if part == 2 {
            counts.remove(&b'J').unwrap_or(0)
        } else {
            0
        };
        let mut groups: Vec<i32> = counts.into_values().collect();
        groups.sort_by(|a, b| b.cmp(a));
        if groups.is_empty() {
            groups.push(0);
        }
        groups[0] += jokers;
        groups.resize(5, 0);
        let ranks: Vec<_> = f[0]
            .bytes()
            .map(|c| order.iter().position(|v| *v == c).unwrap())
            .collect();
        hands.push(((groups, ranks), f[1].parse::<i128>().unwrap()));
    }
    hands.sort_by(|a, b| a.0.cmp(&b.0));
    hands
        .iter()
        .enumerate()
        .map(|(i, (_, bid))| (i as i128 + 1) * bid)
        .sum()
}
fn gcd(mut a: i128, mut b: i128) -> i128 {
    while b != 0 {
        (a, b) = (b, a.rem_euclid(b));
    }
    a.abs()
}
fn egcd(a: i128, b: i128) -> (i128, i128, i128) {
    if b == 0 {
        (a, 1, 0)
    } else {
        let (g, x, y) = egcd(b, a.rem_euclid(b));
        (g, y, x - (a / b) * y)
    }
}
fn crt((a, m): (i128, i128), b: i128, n: i128) -> Option<(i128, i128)> {
    let g = gcd(m, n);
    if (b - a) % g != 0 {
        return None;
    }
    let q = n / g;
    let (_, inv, _) = egcd(m / g, q);
    let modulus = m.checked_mul(q).expect("CRT modulus exceeds i128");
    let k = ((b - a) / g).checked_mul(inv).unwrap().rem_euclid(q);
    Some(((a + m.checked_mul(k).unwrap()).rem_euclid(modulus), modulus))
}
fn combine(
    cs: &BTreeSet<(i128, i128)>,
    period: i128,
    rs: &BTreeSet<i128>,
) -> BTreeSet<(i128, i128)> {
    cs.iter()
        .flat_map(|c| rs.iter().filter_map(move |r| crt(*c, *r, period)))
        .collect()
}
fn at_least((a, m): (i128, i128), minimum: i128) -> i128 {
    a + ((minimum - a + m - 1) / m).max(0) * m
}
fn desert(s: &str, part: usize) -> i128 {
    let mut ls = s.lines();
    let steps = ls.next().unwrap().as_bytes();
    assert!(!steps.is_empty() && steps.iter().all(|c| *c == b'L' || *c == b'R'));
    let mut graph = HashMap::new();
    for l in ls.filter(|l| !l.trim().is_empty()) {
        let ns: Vec<_> = l
            .split(|c: char| !c.is_ascii_alphanumeric())
            .filter(|v| !v.is_empty())
            .collect();
        assert_eq!(ns.len(), 3);
        graph.insert(ns[0], (ns[1], ns[2]));
    }
    let starts = if part == 1 {
        vec!["AAA"]
    } else {
        graph.keys().copied().filter(|n| n.ends_with('A')).collect()
    };
    let mut cycles = vec![];
    let mut threshold = 0;
    for start in starts {
        let (mut node, mut t) = (start, 0usize);
        let mut seen = HashMap::new();
        let mut hits = BTreeSet::new();
        loop {
            let key = (node, t % steps.len());
            if let Some(&mu) = seen.get(&key) {
                cycles.push((mu, t - mu, hits));
                threshold = threshold.max(mu);
                break;
            }
            seen.insert(key, t);
            if if part == 1 {
                node == "ZZZ"
            } else {
                node.ends_with('Z')
            } {
                hits.insert(t);
            }
            let pair = graph[node];
            node = if steps[t % steps.len()] == b'R' {
                pair.1
            } else {
                pair.0
            };
            t += 1;
        }
    }
    for t in 0..threshold {
        if cycles.iter().all(|(mu, p, hits)| {
            if t < *mu {
                hits.contains(&t)
            } else {
                hits.iter().any(|h| *h >= *mu && (t - h) % p == 0)
            }
        }) {
            return t as i128;
        }
    }
    let mut candidates = BTreeSet::from([(0, 1)]);
    for (mu, p, hits) in cycles {
        let rs = hits
            .into_iter()
            .filter(|h| *h >= mu)
            .map(|h| (h % p) as i128)
            .collect();
        candidates = combine(&candidates, p as i128, &rs);
    }
    candidates
        .into_iter()
        .map(|c| at_least(c, threshold as i128))
        .min()
        .expect("destination unreachable")
}
fn history(s: &str, part: usize) -> i128 {
    s.lines()
        .map(|l| {
            let mut row = nums(l);
            if part == 2 {
                row.reverse();
            }
            let mut total = 0;
            while !row.is_empty() {
                total += row[row.len() - 1];
                row = row.windows(2).map(|w| w[1] - w[0]).collect();
            }
            total
        })
        .sum()
}
fn pipe_exits(c: u8) -> Vec<usize> {
    match c {
        b'|' => vec![1, 3],
        b'-' => vec![0, 2],
        b'L' => vec![0, 3],
        b'J' => vec![2, 3],
        b'7' => vec![1, 2],
        b'F' => vec![0, 1],
        _ => vec![],
    }
}
fn pipes(s: &str, part: usize) -> i128 {
    let g = grid(s);
    let (h, w) = (g.len() as i32, g[0].len() as i32);
    let starts: Vec<_> = (0..h)
        .flat_map(|y| (0..w).map(move |x| (x, y)))
        .filter(|(x, y)| g[*y as usize][*x as usize] == b'S')
        .collect();
    assert_eq!(starts.len(), 1);
    let start = starts[0];
    let connections: Vec<_> = (0..4)
        .filter(|d| {
            let (x, y) = add(start, DIRS[*d]);
            x >= 0
                && y >= 0
                && x < w
                && y < h
                && pipe_exits(g[y as usize][x as usize]).contains(&((*d + 2) % 4))
        })
        .collect();
    assert_eq!(connections.len(), 2);
    let mut path = vec![start];
    let mut seen = HashSet::from([start]);
    let (mut current, mut previous) = (start, (-1, -1));
    loop {
        let exits = if current == start {
            connections.clone()
        } else {
            pipe_exits(g[current.1 as usize][current.0 as usize])
        };
        let next = exits
            .into_iter()
            .map(|d| add(current, DIRS[d]))
            .find(|p| *p != previous)
            .unwrap();
        if next == start {
            break;
        }
        assert!(seen.insert(next));
        path.push(next);
        previous = current;
        current = next;
    }
    if part == 1 {
        return (path.len() / 2) as i128;
    }
    let area: i128 = path
        .iter()
        .enumerate()
        .map(|(i, &(x, y))| {
            let (xx, yy) = path[(i + 1) % path.len()];
            i128::from(x) * i128::from(yy) - i128::from(xx) * i128::from(y)
        })
        .sum();
    (area.abs() - path.len() as i128 + 2) / 2
}
fn galaxies(s: &str, part: usize) -> i128 {
    let g = grid(s);
    let ey: Vec<_> = (0..g.len()).filter(|y| !g[*y].contains(&b'#')).collect();
    let ex: Vec<_> = (0..g[0].len())
        .filter(|x| g.iter().all(|r| r[*x] != b'#'))
        .collect();
    let scale = if part == 1 { 1 } else { 999999 };
    let mut ps = vec![];
    for (y, row) in g.iter().enumerate() {
        for (x, c) in row.iter().enumerate() {
            if *c == b'#' {
                ps.push((
                    x as i128 + scale * ex.iter().filter(|e| **e < x).count() as i128,
                    y as i128 + scale * ey.iter().filter(|e| **e < y).count() as i128,
                ));
            }
        }
    }
    let mut total = 0;
    for (i, p) in ps.iter().enumerate() {
        for q in &ps[i + 1..] {
            total += (p.0 - q.0).abs() + (p.1 - q.1).abs();
        }
    }
    total
}
fn spring_visit(
    p: &[u8],
    gs: &[usize],
    i: usize,
    j: usize,
    run: usize,
    memo: &mut HashMap<(usize, usize, usize), i128>,
) -> i128 {
    if i == p.len() {
        return i128::from((j == gs.len() && run == 0) || (j + 1 == gs.len() && run == gs[j]));
    }
    let key = (i, j, run);
    if let Some(v) = memo.get(&key) {
        return *v;
    }
    assert!(b".#?".contains(&p[i]));
    let mut answer = 0;
    if p[i] == b'.' || p[i] == b'?' {
        if run == 0 {
            answer += spring_visit(p, gs, i + 1, j, 0, memo);
        } else if j < gs.len() && run == gs[j] {
            answer += spring_visit(p, gs, i + 1, j + 1, 0, memo);
        }
    }
    if (p[i] == b'#' || p[i] == b'?') && j < gs.len() && run < gs[j] {
        answer += spring_visit(p, gs, i + 1, j, run + 1, memo);
    }
    memo.insert(key, answer);
    answer
}
fn springs(s: &str, part: usize) -> i128 {
    s.lines()
        .map(|l| {
            let f: Vec<_> = l.split_whitespace().collect();
            let n = if part == 1 { 1 } else { 5 };
            let pattern = vec![f[0]; n].join("?");
            let base: Vec<_> = nums(f[1])
                .into_iter()
                .map(|n| usize::try_from(n).unwrap())
                .collect();
            let groups = base.repeat(n);
            assert!(groups.iter().all(|n| *n > 0));
            spring_visit(pattern.as_bytes(), &groups, 0, 0, 0, &mut HashMap::new())
        })
        .sum()
}
fn mirrors(s: &str, part: usize) -> i128 {
    s.split("\n\n")
        .map(|block| {
            let rows = grid(block);
            let cols: Vec<Vec<u8>> = (0..rows[0].len())
                .map(|x| rows.iter().map(|r| r[x]).collect())
                .collect();
            let mut found = vec![];
            for (data, factor) in [(&rows, 100), (&cols, 1)] {
                for split in 1..data.len() {
                    let wrong: usize = data[..split]
                        .iter()
                        .rev()
                        .zip(&data[split..])
                        .map(|(a, b)| a.iter().zip(b).filter(|(x, y)| x != y).count())
                        .sum();
                    if wrong == part - 1 {
                        found.push((split * factor) as i128);
                    }
                }
            }
            assert_eq!(found.len(), 1);
            found[0]
        })
        .sum()
}
fn tilt(g: &mut [Vec<u8>], d: usize) {
    let (h, w) = (g.len() as i32, g[0].len() as i32);
    let (dx, dy) = DIRS[d];
    for iy in 0..h {
        for ix in 0..w {
            let (x, y) = (
                if dx > 0 { w - 1 - ix } else { ix },
                if dy > 0 { h - 1 - iy } else { iy },
            );
            if g[y as usize][x as usize] != b'O' {
                continue;
            }
            let (mut xx, mut yy) = (x, y);
            while xx + dx >= 0
                && xx + dx < w
                && yy + dy >= 0
                && yy + dy < h
                && g[(yy + dy) as usize][(xx + dx) as usize] == b'.'
            {
                xx += dx;
                yy += dy;
            }
            g[y as usize][x as usize] = b'.';
            g[yy as usize][xx as usize] = b'O';
        }
    }
}
fn rocks(s: &str, part: usize) -> i128 {
    let mut g = grid(s);
    if part == 1 {
        tilt(&mut g, 3);
    } else {
        let mut seen = HashMap::new();
        let mut t = 0;
        while t < 1000000000 {
            if let Some(old) = seen.get(&g) {
                let period = t - old;
                let skip = (1000000000 - t) / period;
                if skip > 0 {
                    t += skip * period;
                    continue;
                }
            }
            seen.insert(g.clone(), t);
            for d in [3, 2, 1, 0] {
                tilt(&mut g, d);
            }
            t += 1;
        }
    }
    g.iter()
        .enumerate()
        .map(|(y, r)| (g.len() - y) as i128 * r.iter().filter(|c| **c == b'O').count() as i128)
        .sum()
}
fn holiday_hash(s: &str) -> usize {
    s.bytes().fold(0, |v, c| (v + c as usize) * 17 % 256)
}
fn lenses(s: &str, part: usize) -> i128 {
    let instructions: Vec<_> = s.trim().split(',').collect();
    if part == 1 {
        return instructions.iter().map(|v| holiday_hash(v) as i128).sum();
    }
    let mut boxes: Vec<Vec<(&str, i128)>> = vec![vec![]; 256];
    for raw in instructions {
        let (label, focal) = if let Some(label) = raw.strip_suffix('-') {
            (label, None)
        } else {
            let (l, n) = raw.split_once('=').unwrap();
            (l, Some(n.parse().unwrap()))
        };
        assert!(!label.is_empty() && label.bytes().all(|c| c.is_ascii_lowercase()));
        let b = &mut boxes[holiday_hash(label)];
        let at = b.iter().position(|v| v.0 == label);
        match (focal, at) {
            (None, Some(i)) => {
                b.remove(i);
            }
            (Some(n), Some(i)) => b[i] = (label, n),
            (Some(n), None) => b.push((label, n)),
            _ => (),
        }
    }
    boxes
        .iter()
        .enumerate()
        .map(|(i, b)| {
            b.iter()
                .enumerate()
                .map(|(j, (_, n))| (i + 1) as i128 * (j + 1) as i128 * n)
                .sum::<i128>()
        })
        .sum()
}
fn beam(g: &[Vec<u8>], start: (i32, i32, usize)) -> i128 {
    let mut pending = vec![start];
    let mut seen = HashSet::new();
    let mut lit = HashSet::new();
    while let Some((x, y, d)) = pending.pop() {
        if x < 0
            || y < 0
            || x >= g[0].len() as i32
            || y >= g.len() as i32
            || !seen.insert((x, y, d))
        {
            continue;
        }
        lit.insert((x, y));
        let exits = match g[y as usize][x as usize] {
            b'/' => vec![3 - d],
            b'\\' => vec![d ^ 1],
            b'|' if d % 2 == 0 => vec![1, 3],
            b'-' if d % 2 == 1 => vec![0, 2],
            b'.' | b'|' | b'-' => vec![d],
            _ => panic!("invalid mirror"),
        };
        for nd in exits {
            pending.push((x + DIRS[nd].0, y + DIRS[nd].1, nd));
        }
    }
    lit.len() as i128
}
fn beams(s: &str, part: usize) -> i128 {
    let g = grid(s);
    if part == 1 {
        return beam(&g, (0, 0, 0));
    }
    let (h, w) = (g.len() as i32, g[0].len() as i32);
    (0..w)
        .flat_map(|x| [(x, 0, 1), (x, h - 1, 3)])
        .chain((0..h).flat_map(|y| [(0, y, 0), (w - 1, y, 2)]))
        .map(|p| beam(&g, p))
        .max()
        .unwrap()
}
fn crucible(s: &str, part: usize) -> i128 {
    let g = grid(s);
    let (h, w) = (g.len() as i32, g[0].len() as i32);
    let (minimum, maximum) = if part == 1 { (1, 3) } else { (4, 10) };
    let start = (0, 0, 4usize, 0);
    let mut best = HashMap::from([(start, 0)]);
    let mut queue = BinaryHeap::from([Reverse((0, start))]);
    while let Some(Reverse((cost, (x, y, d, run)))) = queue.pop() {
        if best[&(x, y, d, run)] != cost {
            continue;
        }
        if (x, y) == (w - 1, h - 1) && (d == 4 || run >= minimum) {
            return cost;
        }
        for (nd, dir) in DIRS.iter().enumerate() {
            if d < 4 && (nd == (d + 2) % 4 || (nd != d && run < minimum)) {
                continue;
            }
            let nr = if nd == d { run + 1 } else { 1 };
            let (xx, yy) = add((x, y), *dir);
            if nr > maximum || xx < 0 || yy < 0 || xx >= w || yy >= h {
                continue;
            }
            assert!(g[yy as usize][xx as usize].is_ascii_digit());
            let nc = cost + i128::from(g[yy as usize][xx as usize] - b'0');
            let key = (xx, yy, nd, nr);
            if best.get(&key).is_none_or(|old| nc < *old) {
                best.insert(key, nc);
                queue.push(Reverse((nc, key)));
            }
        }
    }
    panic!("no legal crucible path")
}
fn lagoon(s: &str, part: usize) -> i128 {
    let (mut x, mut y, mut area, mut boundary) = (0, 0, 0, 0);
    for l in s.lines() {
        let f: Vec<_> = l.split_whitespace().collect();
        let (d, n) = if part == 1 {
            ("RDLU".find(f[0]).unwrap(), f[1].parse::<i128>().unwrap())
        } else {
            (
                (f[2].as_bytes()[7] - b'0') as usize,
                i128::from_str_radix(&f[2][2..7], 16).unwrap(),
            )
        };
        assert!(d < 4 && n >= 0);
        let (xx, yy) = (x + i128::from(DIRS[d].0) * n, y + i128::from(DIRS[d].1) * n);
        area += x * yy - y * xx;
        boundary += n;
        x = xx;
        y = yy;
    }
    assert_eq!((x, y), (0, 0));
    (i128::abs(area) + boundary) / 2 + 1
}
#[derive(Clone)]
struct Rule {
    index: Option<usize>,
    op: u8,
    n: i128,
    dest: String,
}
fn workflow_count(
    node: &str,
    bounds: [(i128, i128); 4],
    rules: &HashMap<String, Vec<Rule>>,
    active: &mut HashSet<(String, [(i128, i128); 4])>,
    memo: &mut HashMap<(String, [(i128, i128); 4]), i128>,
) -> i128 {
    if node == "R" {
        return 0;
    }
    if node == "A" {
        return bounds.iter().map(|(a, b)| b - a).product();
    }
    let key = (node.to_string(), bounds);
    if let Some(v) = memo.get(&key) {
        return *v;
    }
    if !active.insert(key.clone()) {
        return 0;
    }
    let mut remaining = bounds;
    let mut total = 0;
    for r in &rules[node] {
        let Some(i) = r.index else {
            total += workflow_count(&r.dest, remaining, rules, active, memo);
            break;
        };
        let (lo, hi) = remaining[i];
        let (yes, no) = if r.op == b'<' {
            ((lo, hi.min(r.n)), (lo.max(r.n), hi))
        } else {
            ((lo.max(r.n + 1), hi), (lo, hi.min(r.n + 1)))
        };
        if yes.0 < yes.1 {
            let mut branch = remaining;
            branch[i] = yes;
            total += workflow_count(&r.dest, branch, rules, active, memo);
        }
        if no.0 >= no.1 {
            break;
        }
        remaining[i] = no;
    }
    active.remove(&key);
    memo.insert(key, total);
    total
}
fn workflows(s: &str, part: usize) -> i128 {
    let (first, second) = s.split_once("\n\n").unwrap();
    let mut rules = HashMap::new();
    for l in first.lines() {
        let (name, body) = l.split_once('{').unwrap();
        let entries: Vec<_> = body
            .strip_suffix('}')
            .unwrap()
            .split(',')
            .map(|raw| {
                if let Some(cond) = raw.split_once(':') {
                    let f = cond.0.as_bytes();
                    Rule {
                        index: Some(b"xmas".iter().position(|c| *c == f[0]).unwrap()),
                        op: f[1],
                        n: cond.0[2..].parse().unwrap(),
                        dest: cond.1.to_string(),
                    }
                } else {
                    Rule {
                        index: None,
                        op: 0,
                        n: 0,
                        dest: raw.to_string(),
                    }
                }
            })
            .collect();
        assert!(entries.last().unwrap().index.is_none());
        rules.insert(name.to_string(), entries);
    }
    if part == 1 {
        second
            .lines()
            .map(|l| {
                let mut values = [0; 4];
                let mut found = HashSet::new();
                for raw in l.trim_matches(['{', '}']).split(',') {
                    let (k, v) = raw.split_once('=').unwrap();
                    let i = "xmas".find(k).unwrap();
                    values[i] = v.parse().unwrap();
                    found.insert(i);
                }
                assert_eq!(found.len(), 4);
                let mut node = "in";
                let mut seen = HashSet::new();
                while node != "A" && node != "R" && seen.insert(node) {
                    let r = rules[node]
                        .iter()
                        .find(|r| {
                            r.index.is_none_or(|i| {
                                if r.op == b'<' {
                                    values[i] < r.n
                                } else {
                                    values[i] > r.n
                                }
                            })
                        })
                        .unwrap();
                    node = &r.dest;
                }
                if node == "A" { values.iter().sum() } else { 0 }
            })
            .sum()
    } else {
        workflow_count(
            "in",
            [(1, 4001); 4],
            &rules,
            &mut HashSet::new(),
            &mut HashMap::new(),
        )
    }
}
#[derive(Clone)]
struct Module {
    kind: u8,
    dest: Vec<String>,
}
#[derive(Clone)]
struct Event {
    path: Vec<usize>,
    high: bool,
}
struct Circuit<'a> {
    network: &'a BTreeMap<String, Module>,
    flips: BTreeMap<String, bool>,
    memory: BTreeMap<String, BTreeMap<String, bool>>,
}
impl<'a> Circuit<'a> {
    fn new(network: &'a BTreeMap<String, Module>) -> Self {
        let mut flips = BTreeMap::new();
        let mut memory = BTreeMap::new();
        for (name, m) in network {
            if m.kind == b'%' {
                flips.insert(name.clone(), false);
            } else if m.kind == b'&' {
                memory.insert(
                    name.clone(),
                    network
                        .iter()
                        .filter(|(_, sm)| sm.dest.contains(name))
                        .map(|(n, _)| (n.clone(), false))
                        .collect(),
                );
            }
        }
        Self {
            network,
            flips,
            memory,
        }
    }
    fn key(&self) -> Vec<bool> {
        self.flips
            .values()
            .copied()
            .chain(self.memory.values().flat_map(|m| m.values().copied()))
            .collect()
    }
    fn press(
        &mut self,
        allowed: Option<&BTreeSet<String>>,
        gate: Option<&str>,
    ) -> ([i128; 2], Vec<Event>, bool) {
        let mut queue = VecDeque::from([(
            "button".to_string(),
            "broadcaster".to_string(),
            false,
            vec![],
        )]);
        let mut counts = [0; 2];
        let mut events = vec![];
        let mut rx = false;
        while let Some((source, name, mut high, path)) = queue.pop_front() {
            counts[usize::from(high)] += 1;
            rx |= name == "rx" && !high;
            if gate == Some(name.as_str()) {
                events.push(Event { path, high });
                continue;
            }
            let Some(m) = self.network.get(&name) else {
                continue;
            };
            if allowed.is_some_and(|a| name != "broadcaster" && !a.contains(&name)) {
                continue;
            }
            if m.kind == b'%' {
                if high {
                    continue;
                }
                let v = self.flips.get_mut(&name).unwrap();
                *v = !*v;
                high = *v;
            } else if m.kind == b'&' {
                let memory = self.memory.get_mut(&name).unwrap();
                *memory.get_mut(&source).unwrap() = high;
                high = !memory.values().all(|v| *v);
            }
            for (i, d) in m.dest.iter().enumerate() {
                if allowed.is_none_or(|a| a.contains(d) || gate == Some(d.as_str())) {
                    let mut next = path.clone();
                    next.push(i);
                    queue.push_back((name.clone(), d.clone(), high, next));
                }
            }
        }
        (counts, events, rx)
    }
}
struct PulseRow {
    last: bool,
    events: Vec<Event>,
}
struct PulseCycle {
    mu: usize,
    period: usize,
    rows: Vec<PulseRow>,
}
fn branches(net: &BTreeMap<String, Module>) -> Option<Vec<PulseCycle>> {
    let parents: Vec<_> = net
        .iter()
        .filter(|(_, m)| m.dest.iter().any(|d| d == "rx"))
        .map(|(n, _)| n.clone())
        .collect();
    if parents.len() != 1 || net[&parents[0]].kind != b'&' {
        return None;
    }
    let gate = &parents[0];
    let sources: Vec<_> = net
        .iter()
        .filter(|(_, m)| m.dest.contains(gate))
        .map(|(n, _)| n.clone())
        .collect();
    if sources.is_empty()
        || sources.iter().any(|n| n == "broadcaster")
        || net
            .values()
            .any(|m| m.dest.iter().any(|d| d == "broadcaster"))
    {
        return None;
    }
    let mut used = BTreeSet::new();
    let mut bs = vec![];
    for source in sources {
        let mut branch = BTreeSet::new();
        let mut pending = vec![source];
        while let Some(node) = pending.pop() {
            if node == "broadcaster" || !branch.insert(node.clone()) {
                continue;
            }
            if &node == gate {
                return None;
            }
            pending.extend(
                net.iter()
                    .filter(|(_, m)| m.dest.contains(&node))
                    .map(|(n, _)| n.clone()),
            );
        }
        if !used.is_disjoint(&branch) {
            return None;
        }
        used.extend(branch.iter().cloned());
        bs.push(branch);
    }
    Some(
        bs.into_iter()
            .map(|branch| {
                let mut c = Circuit::new(net);
                let mut seen = HashMap::new();
                let mut rows = vec![];
                let mut last = false;
                loop {
                    let key = (c.key(), last);
                    if let Some(&mu) = seen.get(&key) {
                        return PulseCycle {
                            mu,
                            period: rows.len() - mu,
                            rows,
                        };
                    }
                    seen.insert(key, rows.len());
                    let (_, events, _) = c.press(Some(&branch), Some(gate));
                    let next = events.last().map_or(last, |e| e.high);
                    rows.push(PulseRow { last, events });
                    last = next;
                }
            })
            .collect(),
    )
}
fn path_compare(a: &[usize], b: &[usize]) -> std::cmp::Ordering {
    a.len().cmp(&b.len()).then_with(|| a.cmp(b))
}
fn pulses(s: &str, part: usize) -> i128 {
    let net: BTreeMap<_, _> = s
        .lines()
        .map(|l| {
            let (a, b) = l.split_once(" -> ").unwrap();
            let kind = if a.starts_with(['%', '&']) {
                a.as_bytes()[0]
            } else {
                b'b'
            };
            let name = if kind == b'b' { a } else { &a[1..] };
            (
                name.to_string(),
                Module {
                    kind,
                    dest: b.split(", ").map(str::to_string).collect(),
                },
            )
        })
        .collect();
    assert!(net.contains_key("broadcaster"));
    let mut c = Circuit::new(&net);
    if part == 1 {
        let mut counts = [0; 2];
        for _ in 0..1000 {
            let (out, _, _) = c.press(None, None);
            for i in 0..2 {
                counts[i] += out[i];
            }
        }
        return counts[0] * counts[1];
    }
    if let Some(cycles) = branches(&net) {
        let threshold = cycles.iter().map(|c| c.mu + 1).max().unwrap();
        for t in 1..threshold {
            if c.press(None, None).2 {
                return t as i128;
            }
        }
        let keys: BTreeSet<_> = cycles
            .iter()
            .flat_map(|c| {
                c.rows[c.mu..]
                    .iter()
                    .flat_map(|r| r.events.iter().filter(|e| e.high).map(|e| e.path.clone()))
            })
            .collect();
        let mut answer = None;
        for key in keys {
            let allowed: Vec<_> = cycles
                .iter()
                .map(|c| {
                    let mut residues = BTreeSet::new();
                    let mut triggers = BTreeSet::new();
                    for i in c.mu..c.mu + c.period {
                        let mut last = c.rows[i].last;
                        for e in &c.rows[i].events {
                            let cmp = path_compare(&e.path, &key);
                            if !cmp.is_gt() {
                                last = e.high;
                            }
                            if cmp.is_eq() && e.high {
                                triggers.insert(((i + 1) % c.period) as i128);
                            }
                        }
                        if last {
                            residues.insert(((i + 1) % c.period) as i128);
                        }
                    }
                    (c.period as i128, residues, triggers)
                })
                .collect();
            for pivot in 0..cycles.len() {
                let mut candidates = BTreeSet::from([(0, 1)]);
                for (i, (period, residues, triggers)) in allowed.iter().enumerate() {
                    let rs = if i == pivot {
                        residues.intersection(triggers).copied().collect()
                    } else {
                        residues.clone()
                    };
                    candidates = combine(&candidates, *period, &rs);
                }
                for candidate in candidates {
                    let t = at_least(candidate, threshold as i128);
                    answer = Some(answer.map_or(t, |v: i128| v.min(t)));
                }
            }
        }
        return answer.expect("rx never receives low");
    }
    let mut seen = HashSet::new();
    let mut t = 0;
    loop {
        assert!(seen.insert(c.key()), "rx never receives low");
        t += 1;
        if c.press(None, None).2 {
            return t;
        }
    }
}
fn garden_walk(g: &[Vec<u8>], start: P, steps: i32, infinite: bool) -> i128 {
    let (n, w) = (g.len() as i32, g[0].len() as i32);
    let neighbours = |p: P| {
        DIRS.into_iter()
            .map(move |d| add(p, d))
            .filter(|q| {
                (infinite || (q.0 >= 0 && q.1 >= 0 && q.0 < w && q.1 < n))
                    && g[q.1.rem_euclid(n) as usize][q.0.rem_euclid(w) as usize] != b'#'
            })
            .collect::<Vec<_>>()
    };
    if steps > 0 && neighbours(start).is_empty() {
        return 0;
    }
    let mut distances = HashMap::from([(start, 0)]);
    let mut queue = VecDeque::from([start]);
    let mut total = 0;
    while let Some(p) = queue.pop_front() {
        let d = distances[&p];
        total += i128::from(d % 2 == steps % 2);
        if d < steps {
            for q in neighbours(p) {
                if let std::collections::hash_map::Entry::Vacant(e) = distances.entry(q) {
                    e.insert(d + 1);
                    queue.push_back(q);
                }
            }
        }
    }
    total
}
pub fn garden(s: &str, steps: i32, infinite: bool) -> i128 {
    let g = grid(s);
    let (n, w) = (g.len() as i32, g[0].len() as i32);
    let starts: Vec<_> = (0..n)
        .flat_map(|y| (0..w).map(move |x| (x, y)))
        .filter(|(x, y)| g[*y as usize][*x as usize] == b'S')
        .collect();
    assert_eq!(starts.len(), 1);
    let start = starts[0];
    if !infinite || steps <= 200 || n != w {
        return garden_walk(&g, start, steps, infinite);
    }
    if steps > 0
        && DIRS.iter().all(|d| {
            let q = add(start, *d);
            g[q.1.rem_euclid(n) as usize][q.0.rem_euclid(w) as usize] == b'#'
        })
    {
        return 0;
    }
    for k in 1..=4 {
        let mut distances = HashMap::from([(start, 0)]);
        let mut queue = VecDeque::from([start]);
        while let Some(p) = queue.pop_front() {
            for dir in DIRS {
                let q = add(p, dir);
                if q.0 >= -(k + 2) * n
                    && q.1 >= -(k + 2) * n
                    && q.0 < (k + 3) * n
                    && q.1 < (k + 3) * n
                    && g[q.1.rem_euclid(n) as usize][q.0.rem_euclid(n) as usize] != b'#'
                    && !distances.contains_key(&q)
                {
                    distances.insert(q, distances[&p] + 1);
                    queue.push_back(q);
                }
            }
        }
        let label = |(x, y): P| {
            let (xx, yy) = (x.rem_euclid(n), y.rem_euclid(n));
            let (tx, ty) = ((x - xx) / n, (y - yy) / n);
            let (cx, cy) = (tx.clamp(-k, k), ty.clamp(-k, k));
            distances
                .get(&(cx * n + xx, cy * n + yy))
                .map(|d| d + n * ((tx - cx).abs() + (ty - cy).abs()))
        };
        let mut valid = true;
        for ty in -k - 1..=k + 1 {
            for tx in -k - 1..=k + 1 {
                for yy in 0..n {
                    for xx in 0..n {
                        if g[yy as usize][xx as usize] == b'#' {
                            continue;
                        }
                        let p = (tx * n + xx, ty * n + yy);
                        let d = label(p);
                        let neighbours: Vec<_> = DIRS
                            .iter()
                            .map(|dir| add(p, *dir))
                            .filter(|q| {
                                g[q.1.rem_euclid(n) as usize][q.0.rem_euclid(n) as usize] != b'#'
                            })
                            .map(label)
                            .collect();
                        match d {
                            None => valid &= neighbours.iter().all(Option::is_none),
                            Some(d) => {
                                valid &= neighbours
                                    .iter()
                                    .all(|v| v.is_some_and(|v| (v - d).abs() <= 1));
                                valid &= (p == start && d == 0)
                                    || (d > 0 && neighbours.contains(&Some(d - 1)));
                            }
                        }
                    }
                }
            }
        }
        if !valid {
            continue;
        }
        let mut total = 0;
        for ty in -k..=k {
            for tx in -k..=k {
                let dimensions = i32::from(tx.abs() == k) + i32::from(ty.abs() == k);
                for y in 0..n {
                    for x in 0..n {
                        let Some(&d) = distances.get(&(tx * n + x, ty * n + y)) else {
                            continue;
                        };
                        if d > steps {
                            continue;
                        }
                        if dimensions == 0 {
                            total += i128::from((steps - d) % 2 == 0);
                            continue;
                        }
                        let limit = (steps - d) / n;
                        let (first, stride) = if n % 2 == 0 {
                            if (steps - d) % 2 != 0 {
                                continue;
                            }
                            (0, 1)
                        } else {
                            ((steps - d) % 2, 2)
                        };
                        let count = if limit < first {
                            0
                        } else {
                            (limit - first) / stride + 1
                        } as i128;
                        total += if dimensions == 1 {
                            count
                        } else {
                            count * i128::from(first + 1)
                                + i128::from(stride) * count * (count - 1) / 2
                        };
                    }
                }
            }
        }
        return total;
    }
    garden_walk(&g, start, steps, infinite)
}
fn bricks(s: &str, part: usize) -> i128 {
    let mut bs: Vec<_> = s.lines().map(nums).collect();
    bs.sort_by_key(|b| b[2]);
    let mut top: HashMap<(i128, i128), (i128, usize)> = HashMap::new();
    let mut parents = vec![HashSet::<usize>::new(); bs.len()];
    let mut children = vec![Vec::<usize>::new(); bs.len()];
    for (i, b) in bs.iter().enumerate() {
        assert!(b.len() == 6 && b[0] <= b[3] && b[1] <= b[4] && b[2] >= 1 && b[2] <= b[5]);
        let cells: Vec<_> = (b[0]..=b[3])
            .flat_map(|x| (b[1]..=b[4]).map(move |y| (x, y)))
            .collect();
        let height = cells
            .iter()
            .map(|p| top.get(p).map_or(0, |(h, _)| *h))
            .max()
            .unwrap();
        parents[i] = cells
            .iter()
            .filter_map(|p| {
                top.get(p)
                    .and_then(|(h, id)| if *h == height { Some(*id) } else { None })
            })
            .collect();
        for &p in &parents[i] {
            children[p].push(i);
        }
        for p in cells {
            top.insert(p, (height + b[5] - b[2] + 1, i));
        }
    }
    if part == 1 {
        return (0..bs.len())
            .filter(|i| children[*i].iter().all(|c| parents[*c].len() > 1))
            .count() as i128;
    }
    (0..bs.len())
        .map(|i| {
            let mut fallen = HashSet::from([i]);
            let mut queue: VecDeque<_> = children[i].iter().copied().collect();
            while let Some(b) = queue.pop_front() {
                if !fallen.contains(&b) && parents[b].is_subset(&fallen) {
                    fallen.insert(b);
                    queue.extend(children[b].iter().copied());
                }
            }
            fallen.len() as i128 - 1
        })
        .sum()
}
fn hike_neighbours(p: P, slopes: bool, g: &[Vec<u8>], cells: &HashSet<P>) -> Vec<P> {
    let forced = b">v<^"
        .iter()
        .position(|c| *c == g[p.1 as usize][p.0 as usize]);
    let ds = if slopes && forced.is_some() {
        vec![forced.unwrap()]
    } else {
        vec![0, 1, 2, 3]
    };
    ds.into_iter()
        .map(|d| add(p, DIRS[d]))
        .filter(|p| cells.contains(p))
        .collect()
}
fn longest(node: P, end: P, graph: &HashMap<P, Vec<(P, i128)>>, visited: &mut HashSet<P>) -> i128 {
    if node == end {
        return 0;
    }
    let mut best = -1;
    for &(next, d) in graph.get(&node).unwrap_or(&vec![]) {
        if visited.insert(next) {
            let tail = longest(next, end, graph, visited);
            if tail >= 0 {
                best = best.max(d + tail);
            }
            visited.remove(&next);
        }
    }
    best
}
fn hike(s: &str, part: usize) -> i128 {
    let g = grid(s);
    let start = (g[0].iter().position(|c| *c == b'.').unwrap() as i32, 0);
    let end = (
        g[g.len() - 1].iter().position(|c| *c == b'.').unwrap() as i32,
        g.len() as i32 - 1,
    );
    let cells: HashSet<_> = (0..g.len() as i32)
        .flat_map(|y| (0..g[0].len() as i32).map(move |x| (x, y)))
        .filter(|(x, y)| g[*y as usize][*x as usize] != b'#')
        .collect();
    let nodes: HashSet<_> = cells
        .iter()
        .copied()
        .filter(|p| *p == start || *p == end || hike_neighbours(*p, false, &g, &cells).len() != 2)
        .collect();
    let mut graph: HashMap<P, Vec<(P, i128)>> = HashMap::new();
    for &node in &nodes {
        for next in hike_neighbours(node, part == 1, &g, &cells) {
            let (mut previous, mut current, mut distance) = (node, next, 1);
            let mut seen = HashSet::from([node]);
            while !nodes.contains(&current) {
                if !seen.insert(current) {
                    break;
                }
                let exits: Vec<_> = hike_neighbours(current, part == 1, &g, &cells)
                    .into_iter()
                    .filter(|p| *p != previous)
                    .collect();
                if exits.len() != 1 {
                    break;
                }
                previous = current;
                current = exits[0];
                distance += 1;
            }
            if nodes.contains(&current) && current != node {
                graph.entry(node).or_default().push((current, distance));
            }
        }
    }
    let answer = longest(start, end, &graph, &mut HashSet::from([start]));
    assert!(answer >= 0, "no hiking route");
    answer
}
fn hail(s: &str) -> Vec<Vec<BigInt>> {
    s.lines()
        .map(|l| {
            let v = nums(l);
            assert_eq!(v.len(), 6);
            v.into_iter().map(BigInt::from).collect()
        })
        .collect()
}
pub fn intersections(s: &str, lo: i128, hi: i128) -> usize {
    let stones = hail(s);
    let mut total = 0;
    for (i, p) in stones.iter().enumerate() {
        for q in &stones[i + 1..] {
            let det = &p[3] * &q[4] - &p[4] * &q[3];
            if det.is_zero() {
                continue;
            }
            let (dx, dy) = (&q[0] - &p[0], &q[1] - &p[1]);
            let t = Rat::new(&dx * &q[4] - &dy * &q[3], det.clone());
            let u = Rat::new(&dx * &p[4] - &dy * &p[3], det);
            if !t.is_negative()
                && !u.is_negative()
                && (0..2).all(|k| {
                    let value =
                        Rat::from_integer(p[k].clone()) + &t * Rat::from_integer(p[k + 3].clone());
                    value >= Rat::from_integer(lo.into()) && value <= Rat::from_integer(hi.into())
                })
            {
                total += 1;
            }
        }
    }
    total
}
fn cross(a: &[BigInt], b: &[BigInt]) -> Vec<BigInt> {
    (0..3)
        .map(|i| &a[(i + 1) % 3] * &b[(i + 2) % 3] - &a[(i + 2) % 3] * &b[(i + 1) % 3])
        .collect()
}
fn rock(s: &str) -> BigInt {
    let stones = hail(s);
    let (p, v) = (&stones[0][..3], &stones[0][3..]);
    let mut basis: BTreeMap<usize, Vec<Rat>> = BTreeMap::new();
    for stone in &stones[1..] {
        let (q, w) = (&stone[..3], &stone[3..]);
        let dv: Vec<_> = v.iter().zip(w).map(|(a, b)| a - b).collect();
        let dp: Vec<_> = p.iter().zip(q).map(|(a, b)| a - b).collect();
        let rhs: Vec<_> = cross(p, v)
            .into_iter()
            .zip(cross(q, w))
            .map(|(a, b)| a - b)
            .collect();
        let columns: Vec<_> = (0..6)
            .map(|j| {
                let unit: Vec<_> = (0..3).map(|i| BigInt::from(i == j % 3)).collect();
                if j < 3 {
                    cross(&unit, &dv)
                } else {
                    cross(&dp, &unit)
                }
            })
            .collect();
        for c in 0..3 {
            let mut row: Vec<_> = columns
                .iter()
                .map(|col| Rat::from_integer(col[c].clone()))
                .chain([Rat::from_integer(rhs[c].clone())])
                .collect();
            for (&pivot, known) in &basis {
                let factor = row[pivot].clone();
                for j in 0..7 {
                    row[j] -= &factor * &known[j];
                }
            }
            if let Some(pivot) = (0..6).find(|j| !row[*j].is_zero()) {
                let divisor = row[pivot].clone();
                for value in &mut row {
                    *value /= &divisor;
                }
                basis.insert(pivot, row);
            } else {
                assert!(row[6].is_zero(), "inconsistent hailstones");
            }
        }
    }
    assert_eq!(basis.len(), 6, "rock not uniquely determined");
    let mut answer = vec![Rat::zero(); 6];
    for i in (0..6).rev() {
        answer[i] = basis[&i][6].clone();
        for j in i + 1..6 {
            let delta = &basis[&i][j] * &answer[j];
            answer[i] -= delta;
        }
    }
    for stone in &stones {
        let t = (0..3)
            .find(|i| answer[i + 3] != Rat::from_integer(stone[i + 3].clone()))
            .map(|i| {
                (&answer[i] - Rat::from_integer(stone[i].clone()))
                    / (Rat::from_integer(stone[i + 3].clone()) - &answer[i + 3])
            })
            .unwrap_or_else(Rat::zero);
        assert!(!t.is_negative());
        for i in 0..3 {
            assert_eq!(
                &answer[i] + &t * &answer[i + 3],
                Rat::from_integer(stone[i].clone()) + &t * Rat::from_integer(stone[i + 3].clone()),
                "rock misses hailstone"
            );
        }
    }
    let total = &answer[0] + &answer[1] + &answer[2];
    assert!(total.is_integer());
    total.to_integer()
}
fn cut(s: &str) -> i128 {
    let mut edges = BTreeSet::new();
    for l in s.lines() {
        let (a, bs) = l.split_once(':').unwrap();
        for b in bs.split_whitespace() {
            if a != b {
                edges.insert(if a < b { (a, b) } else { (b, a) });
            }
        }
    }
    let names: Vec<_> = edges
        .iter()
        .flat_map(|(a, b)| [*a, *b])
        .collect::<BTreeSet<_>>()
        .into_iter()
        .collect();
    let n = names.len();
    assert!(n > 1);
    let mut weights = vec![vec![0i128; n]; n];
    for (a, b) in edges {
        let (i, j) = (
            names.binary_search(&a).unwrap(),
            names.binary_search(&b).unwrap(),
        );
        weights[i][j] += 1;
        weights[j][i] += 1;
    }
    let mut sizes = vec![1; n];
    let mut vertices: Vec<_> = (0..n).collect();
    let (mut best, mut answer) = (i128::MAX, 0);
    while vertices.len() > 1 {
        let mut used = HashSet::new();
        let mut connection = vec![0; n];
        let mut previous = 0;
        for phase in 0..vertices.len() {
            let selected = *vertices
                .iter()
                .filter(|v| !used.contains(*v))
                .max_by_key(|v| connection[**v])
                .unwrap();
            used.insert(selected);
            if phase == vertices.len() - 1 {
                if connection[selected] < best {
                    best = connection[selected];
                    answer = sizes[selected] * (n as i128 - sizes[selected]);
                }
                for &v in &vertices {
                    if v != previous && v != selected {
                        weights[previous][v] += weights[selected][v];
                        weights[v][previous] = weights[previous][v];
                    }
                }
                sizes[previous] += sizes[selected];
                vertices.retain(|v| *v != selected);
                break;
            }
            previous = selected;
            for &v in &vertices {
                if !used.contains(&v) {
                    connection[v] += weights[selected][v];
                }
            }
        }
    }
    answer
}
