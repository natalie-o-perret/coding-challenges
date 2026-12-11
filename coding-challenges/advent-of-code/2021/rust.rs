use std::cmp::{max, min, Reverse};
use std::collections::{BinaryHeap, HashMap, HashSet, VecDeque};
use std::convert::TryInto;

fn lines(s: &str) -> Vec<&str> {
    s.lines().map(str::trim).filter(|s| !s.is_empty()).collect()
}
fn csv(s: &str) -> Vec<i64> {
    s.trim()
        .split(',')
        .map(|v| v.trim().parse().expect("invalid comma-separated integer"))
        .collect()
}
fn interval(s: &str) -> (i64, i64) {
    let (a, b) = s.split_once("..").expect("invalid interval");
    let (a, b) = (
        a.parse().expect("invalid lower bound"),
        b.parse().expect("invalid upper bound"),
    );
    assert!(a <= b, "reversed interval");
    (a, b)
}
fn triangular(n: i128) -> i128 {
    assert!(n >= 0);
    let next = n.checked_add(1).expect("triangular number overflow");
    if n % 2 == 0 {
        (n / 2).checked_mul(next).unwrap()
    } else {
        n.checked_mul(next / 2).unwrap()
    }
}
fn grid(s: &str) -> Vec<Vec<u8>> {
    let rows: Vec<Vec<u8>> = lines(s)
        .iter()
        .map(|s| {
            s.bytes()
                .map(|c| {
                    assert!(c.is_ascii_digit(), "invalid grid digit");
                    c - b'0'
                })
                .collect()
        })
        .collect();
    assert!(!rows.is_empty() && !rows[0].is_empty());
    assert!(rows.iter().all(|r| r.len() == rows[0].len()));
    rows
}
fn neighbours(y: usize, x: usize, h: usize, w: usize) -> Vec<(usize, usize)> {
    let mut result = Vec::new();
    if y > 0 {
        result.push((y - 1, x));
    }
    if x > 0 {
        result.push((y, x - 1));
    }
    if y + 1 < h {
        result.push((y + 1, x));
    }
    if x + 1 < w {
        result.push((y, x + 1));
    }
    result
}

fn day01(s: &str, p: u8) -> i128 {
    let a: Vec<i64> = lines(s).iter().map(|x| x.parse().unwrap()).collect();
    let gap = if p == 1 { 1 } else { 3 };
    (gap..a.len()).filter(|&i| a[i] > a[i - gap]).count() as i128
}
fn day02(s: &str, p: u8) -> i128 {
    let (mut x, mut y, mut aim) = (0i128, 0i128, 0i128);
    for line in lines(s) {
        let a: Vec<_> = line.split_whitespace().collect();
        assert_eq!(a.len(), 2);
        let n: i128 = a[1].parse().unwrap();
        assert!(n >= 0);
        match a[0] {
            "forward" => {
                x = x.checked_add(n).expect("horizontal position overflow");
                if p == 2 {
                    y = y
                        .checked_add(aim.checked_mul(n).expect("depth overflow"))
                        .expect("depth overflow");
                }
            }
            "down" => {
                if p == 1 {
                    y = y.checked_add(n).expect("depth overflow")
                } else {
                    aim = aim.checked_add(n).expect("aim overflow")
                }
            }
            "up" => {
                if p == 1 {
                    y = y.checked_sub(n).expect("depth overflow")
                } else {
                    aim = aim.checked_sub(n).expect("aim overflow")
                }
            }
            _ => panic!("invalid command"),
        }
    }
    x.checked_mul(y).expect("answer overflow")
}
fn day03(s: &str, p: u8) -> i128 {
    let a = lines(s);
    assert!(!a.is_empty() && a[0].len() <= 63);
    let n = a[0].len();
    assert!(
        n > 0
            && a.iter()
                .all(|s| s.len() == n && s.bytes().all(|c| c == b'0' || c == b'1'))
    );
    if p == 1 {
        let mut gamma = 0i128;
        for i in 0..n {
            gamma = gamma * 2
                + i128::from(a.iter().filter(|s| s.as_bytes()[i] == b'1').count() * 2 >= a.len());
        }
        return gamma * (((1i128 << n) - 1) ^ gamma);
    }
    let rating = |oxygen: bool| {
        let mut b = a.clone();
        for i in 0..n {
            if b.len() == 1 {
                break;
            }
            let ones = b.iter().filter(|s| s.as_bytes()[i] == b'1').count();
            let bit = if ones == 0 {
                b'0'
            } else if ones == b.len() || (ones * 2 >= b.len()) == oxygen {
                b'1'
            } else {
                b'0'
            };
            b.retain(|s| s.as_bytes()[i] == bit);
        }
        assert!(b.iter().all(|v| v == &b[0]));
        i128::from_str_radix(b[0], 2).unwrap()
    };
    rating(true) * rating(false)
}
fn day04(s: &str, p: u8) -> i128 {
    let text = s.replace('\r', "");
    let mut sections = text.trim().split("\n\n");
    let draws = csv(sections.next().expect("draws"));
    let boards: Vec<Vec<i64>> = sections
        .map(|s| {
            let rows = lines(s);
            assert_eq!(rows.len(), 5, "bingo board needs five rows");
            rows.iter()
                .flat_map(|row| {
                    let values: Vec<i64> = row
                        .split_whitespace()
                        .map(|v| v.parse().expect("invalid board integer"))
                        .collect();
                    assert_eq!(values.len(), 5);
                    values
                })
                .collect()
        })
        .collect();
    assert!(!boards.is_empty() && boards.iter().all(|b| b.len() == 25));
    assert!(draws.iter().chain(boards.iter().flatten()).all(|&n| n >= 0));
    let mut marked = vec![[false; 25]; boards.len()];
    let mut won = vec![false; boards.len()];
    let mut last = None;
    for draw in draws {
        for (i, b) in boards.iter().enumerate() {
            if won[i] {
                continue;
            }
            for j in 0..25 {
                marked[i][j] |= b[j] == draw;
            }
            if (0..5).any(|r| {
                (0..5).all(|c| marked[i][r * 5 + c]) || (0..5).all(|c| marked[i][c * 5 + r])
            }) {
                won[i] = true;
                last = Some(
                    b.iter()
                        .enumerate()
                        .filter(|(j, _)| !marked[i][*j])
                        .map(|(_, v)| i128::from(*v))
                        .sum::<i128>()
                        .checked_mul(i128::from(draw))
                        .expect("bingo score overflow"),
                );
                if p == 1 {
                    return last.unwrap();
                }
            }
        }
    }
    assert!(won.iter().all(|w| *w), "not all boards win");
    last.expect("no winner")
}
fn day05(s: &str, p: u8) -> i128 {
    let mut counts = HashMap::new();
    for line in lines(s) {
        let (left, right) = line.split_once(" -> ").expect("invalid vent delimiter");
        let (a, b) = (csv(left), csv(right));
        assert!(a.len() == 2 && b.len() == 2);
        let (dx, dy) = (
            i128::from(b[0]) - i128::from(a[0]),
            i128::from(b[1]) - i128::from(a[1]),
        );
        if dx != 0 && dy != 0 {
            if p == 1 {
                continue;
            }
            assert_eq!(dx.abs(), dy.abs(), "non-45-degree diagonal");
        }
        for i in 0..=max(dx.abs(), dy.abs()) {
            *counts
                .entry((
                    i128::from(a[0]) + dx.signum() * i,
                    i128::from(a[1]) + dy.signum() * i,
                ))
                .or_insert(0u64) += 1;
        }
    }
    counts.values().filter(|&&c| c >= 2).count() as i128
}
fn fish(s: &str, days: usize) -> u128 {
    let mut a = [0u128; 9];
    for n in csv(s) {
        assert!((0..=8).contains(&n));
        a[n as usize] += 1;
    }
    for _ in 0..days {
        let births = a[0];
        a.rotate_left(1);
        a[6] = a[6].checked_add(births).unwrap();
    }
    a.iter().try_fold(0u128, |x, y| x.checked_add(*y)).unwrap()
}
fn day07(s: &str, p: u8) -> i128 {
    let mut a = csv(s);
    assert!(!a.is_empty());
    a.sort_unstable();
    let cost = |x: i128| {
        a.iter()
            .map(|v| {
                let d = (i128::from(*v) - x).abs();
                if p == 1 {
                    d
                } else {
                    triangular(d)
                }
            })
            .try_fold(0i128, |a, b| a.checked_add(b))
            .expect("fuel cost overflow")
    };
    if p == 1 {
        cost(i128::from(a[a.len() / 2]))
    } else {
        let mean = a
            .iter()
            .map(|&x| i128::from(x))
            .sum::<i128>()
            .div_euclid(a.len() as i128);
        min(cost(mean), cost(mean + 1))
    }
}
fn mask(s: &str) -> u8 {
    let mut m = 0;
    for c in s.bytes() {
        assert!((b'a'..=b'g').contains(&c) && m & (1 << (c - b'a')) == 0);
        m |= 1 << (c - b'a');
    }
    m
}
fn day08(s: &str, p: u8) -> i128 {
    let mut total = 0;
    for line in lines(s) {
        let (left, right) = line.split_once('|').expect("display delimiter");
        let patterns: Vec<u8> = left.split_whitespace().map(mask).collect();
        let output: Vec<u8> = right.split_whitespace().map(mask).collect();
        assert_eq!(patterns.len(), 10);
        assert_eq!(output.len(), 4);
        if p == 1 {
            total += output
                .iter()
                .filter(|m| matches!(m.count_ones(), 2 | 3 | 4 | 7))
                .count() as i128;
            continue;
        }
        let mut d = [0u8; 10];
        for &m in &patterns {
            match m.count_ones() {
                2 => d[1] = m,
                3 => d[7] = m,
                4 => d[4] = m,
                7 => d[8] = m,
                _ => (),
            }
        }
        assert!(d[1] != 0 && d[4] != 0 && d[7] != 0 && d[8] != 0);
        for &m in &patterns {
            if m.count_ones() == 6 {
                let i = if m & d[4] == d[4] {
                    9
                } else if m & d[1] == d[1] {
                    0
                } else {
                    6
                };
                d[i] = m;
            }
        }
        for &m in &patterns {
            if m.count_ones() == 5 {
                let i = if m & d[1] == d[1] {
                    3
                } else if m & d[6] == m {
                    5
                } else {
                    2
                };
                d[i] = m;
            }
        }
        assert!(d.iter().all(|&m| m != 0) && d.iter().copied().collect::<HashSet<_>>().len() == 10);
        total += output.iter().fold(0i128, |v, m| {
            v * 10 + d.iter().position(|v| v == m).expect("unknown digit") as i128
        });
    }
    total
}
fn day09(s: &str, p: u8) -> i128 {
    let a = grid(s);
    let (h, w) = (a.len(), a[0].len());
    let low = |y, x| {
        neighbours(y, x, h, w)
            .iter()
            .all(|&(yy, xx)| a[yy][xx] > a[y][x])
    };
    if p == 1 {
        return (0..h)
            .flat_map(|y| (0..w).map(move |x| (y, x)))
            .filter(|&(y, x)| low(y, x))
            .map(|(y, x)| i128::from(a[y][x]) + 1)
            .sum();
    }
    let mut owner = vec![vec![None; w]; h];
    let mut sizes = Vec::new();
    for level in 0..9 {
        for y in 0..h {
            for x in 0..w {
                if a[y][x] != level {
                    continue;
                }
                let id = if low(y, x) {
                    sizes.push(0i128);
                    sizes.len() - 1
                } else {
                    let mut candidate = None;
                    for (ny, nx) in neighbours(y, x, h, w) {
                        if a[ny][nx] >= level {
                            continue;
                        }
                        let id = owner[ny][nx].expect("missing downhill basin");
                        assert!(
                            candidate.is_none() || candidate == Some(id),
                            "ambiguous downhill basin"
                        );
                        candidate = Some(id);
                    }
                    candidate.expect("cell has no downhill basin")
                };
                owner[y][x] = Some(id);
                sizes[id] += 1;
            }
        }
    }
    sizes.sort_unstable_by(|a, b| b.cmp(a));
    assert!(sizes.len() >= 3);
    sizes[..3]
        .iter()
        .try_fold(1i128, |a, b| a.checked_mul(*b))
        .expect("basin product overflow")
}
fn day10(s: &str, p: u8) -> i128 {
    let mut corrupt = 0;
    let mut scores = Vec::new();
    for line in lines(s) {
        let mut stack = Vec::new();
        let mut bad = false;
        for c in line.bytes() {
            if let Some(i) = b"([{<".iter().position(|&x| x == c) {
                stack.push(i);
            } else {
                let i = b")]}>"
                    .iter()
                    .position(|&x| x == c)
                    .expect("invalid bracket");
                if stack.pop() != Some(i) {
                    corrupt += [3, 57, 1197, 25137][i];
                    bad = true;
                    break;
                }
            }
        }
        if !bad && !stack.is_empty() {
            scores.push(stack.iter().rev().fold(0i128, |v, &i| {
                v.checked_mul(5)
                    .unwrap()
                    .checked_add(i as i128 + 1)
                    .unwrap()
            }));
        }
    }
    if p == 1 {
        corrupt
    } else {
        scores.sort_unstable();
        assert!(!scores.is_empty(), "no completion median");
        scores[scores.len() / 2]
    }
}
fn flash(a: &mut [Vec<u8>]) -> usize {
    let (h, w) = (a.len(), a[0].len());
    let mut q = Vec::new();
    for (y, row) in a.iter_mut().enumerate() {
        for (x, v) in row.iter_mut().enumerate() {
            *v += 1;
            if *v == 10 {
                q.push((y, x));
            }
        }
    }
    let mut i = 0;
    while i < q.len() {
        let (y, x) = q[i];
        i += 1;
        for yy in y.saturating_sub(1)..=min(y + 1, h - 1) {
            for xx in x.saturating_sub(1)..=min(x + 1, w - 1) {
                if yy != y || xx != x {
                    a[yy][xx] += 1;
                    if a[yy][xx] == 10 {
                        q.push((yy, xx));
                    }
                }
            }
        }
    }
    for row in a {
        for v in row {
            if *v > 9 {
                *v = 0;
            }
        }
    }
    q.len()
}
fn day11(s: &str, p: u8) -> i128 {
    let mut a = grid(s);
    let mut total = 0;
    let mut seen = HashSet::new();
    for step in 1.. {
        if p == 2 {
            assert!(seen.insert(a.clone()), "no synchronised flash");
        }
        let count = flash(&mut a);
        total += count;
        if p == 1 && step == 100 {
            return total as i128;
        }
        if p == 2 && count == a.len() * a[0].len() {
            return step;
        }
    }
    unreachable!()
}
fn day12(s: &str, p: u8) -> u128 {
    let mut ids = HashMap::new();
    let mut edges = Vec::new();
    for line in lines(s) {
        let (a, b) = line.split_once('-').expect("invalid cave edge");
        assert!(
            !a.is_empty()
                && !b.is_empty()
                && [a, b]
                    .iter()
                    .all(|n| n.bytes().all(|c| c.is_ascii_lowercase())
                        || n.bytes().all(|c| c.is_ascii_uppercase()))
        );
        for name in [a, b] {
            if !ids.contains_key(name) {
                ids.insert(name, ids.len());
            }
        }
        edges.push((ids[a], ids[b]));
    }
    let start = ids["start"];
    let end = ids["end"];
    let n = ids.len();
    let mut small = vec![None; n];
    let mut bits = 0;
    for (&name, &id) in &ids {
        if name.as_bytes()[0].is_ascii_lowercase() {
            assert!(bits < 128, "too many small caves");
            small[id] = Some(bits);
            bits += 1;
        }
    }
    let mut graph = vec![HashSet::new(); n];
    for (a, b) in edges {
        graph[a].insert(b);
        graph[b].insert(a);
    }
    type State = (usize, u128, bool);
    let initial: State = (start, 1 << small[start].unwrap(), p == 1);
    let mut states = vec![initial];
    let mut indexes = HashMap::from([(initial, 0)]);
    let mut next = Vec::new();
    let mut head = 0;
    while head < states.len() {
        let (at, mask, used) = states[head];
        let mut out = Vec::new();
        if at != end {
            for &to in &graph[at] {
                if to == start {
                    continue;
                }
                let (mut m, mut u) = (mask, used);
                if let Some(bit) = small[to] {
                    if m & (1 << bit) != 0 {
                        if u || to == end {
                            continue;
                        }
                        u = true;
                    }
                    m |= 1 << bit;
                }
                let state = (to, m, u);
                let len = states.len();
                let id = *indexes.entry(state).or_insert_with(|| {
                    states.push(state);
                    len
                });
                out.push(id);
            }
        }
        next.push(out);
        head += 1;
    }
    let mut reverse = vec![Vec::new(); states.len()];
    for (i, row) in next.iter().enumerate() {
        for &j in row {
            reverse[j].push(i);
        }
    }
    // Dead big-cave cycles do not add start-to-end paths.
    let mut useful = vec![false; states.len()];
    let mut q = VecDeque::new();
    for (i, state) in states.iter().enumerate() {
        if state.0 == end {
            useful[i] = true;
            q.push_back(i);
        }
    }
    while let Some(i) = q.pop_front() {
        for &j in &reverse[i] {
            if !useful[j] {
                useful[j] = true;
                q.push_back(j);
            }
        }
    }
    fn count(
        i: usize,
        end: usize,
        states: &[State],
        next: &[Vec<usize>],
        useful: &[bool],
        active: &mut [bool],
        memo: &mut [Option<u128>],
    ) -> u128 {
        if !useful[i] {
            return 0;
        }
        if states[i].0 == end {
            return 1;
        }
        if let Some(n) = memo[i] {
            return n;
        }
        assert!(!active[i], "unbounded big-cave cycle");
        active[i] = true;
        let n = next[i].iter().fold(0u128, |n, &j| {
            n.checked_add(count(j, end, states, next, useful, active, memo))
                .unwrap()
        });
        active[i] = false;
        memo[i] = Some(n);
        n
    }
    count(
        0,
        end,
        &states,
        &next,
        &useful,
        &mut vec![false; states.len()],
        &mut vec![None; states.len()],
    )
}
fn day13(s: &str, p: u8) -> String {
    let mut points = HashSet::new();
    let mut folds = Vec::new();
    for line in lines(s) {
        if let Some(rest) = line.strip_prefix("fold along ") {
            let (axis, v) = rest.split_once('=').unwrap();
            assert!(axis == "x" || axis == "y");
            folds.push((axis, v.parse::<i64>().unwrap()));
        } else {
            let a = csv(line);
            assert_eq!(a.len(), 2);
            points.insert((a[0], a[1]));
        }
    }
    assert!(!folds.is_empty());
    for (axis, v) in folds.into_iter().take(if p == 1 { 1 } else { usize::MAX }) {
        points = points
            .into_iter()
            .map(|(x, y)| {
                if axis == "x" {
                    (
                        if x > v {
                            (2 * i128::from(v) - i128::from(x))
                                .try_into()
                                .expect("fold coordinate overflow")
                        } else {
                            x
                        },
                        y,
                    )
                } else {
                    (
                        x,
                        if y > v {
                            (2 * i128::from(v) - i128::from(y))
                                .try_into()
                                .expect("fold coordinate overflow")
                        } else {
                            y
                        },
                    )
                }
            })
            .collect();
    }
    if p == 1 {
        return points.len().to_string();
    }
    assert!(!points.is_empty());
    let (x0, x1, y0, y1) = (
        points.iter().map(|v| v.0).min().unwrap(),
        points.iter().map(|v| v.0).max().unwrap(),
        points.iter().map(|v| v.1).min().unwrap(),
        points.iter().map(|v| v.1).max().unwrap(),
    );
    (y0..=y1)
        .map(|y| {
            (x0..=x1)
                .map(|x| if points.contains(&(x, y)) { '#' } else { '.' })
                .collect::<String>()
        })
        .collect::<Vec<_>>()
        .join("\n")
}
fn polymer(s: &str, steps: usize) -> u128 {
    let a = lines(s);
    assert!(!a.is_empty() && a[0].bytes().all(|c| c.is_ascii_uppercase()));
    let template = a[0].as_bytes();
    let mut rules = HashMap::new();
    for line in &a[1..] {
        let (l, r) = line.split_once(" -> ").unwrap();
        assert!(
            l.len() == 2
                && r.len() == 1
                && l.bytes().chain(r.bytes()).all(|c| c.is_ascii_uppercase())
        );
        assert!(rules
            .insert((l.as_bytes()[0], l.as_bytes()[1]), r.as_bytes()[0])
            .is_none());
    }
    let mut pairs = HashMap::new();
    for pair in template.windows(2) {
        *pairs.entry((pair[0], pair[1])).or_insert(0u128) += 1;
    }
    for _ in 0..steps {
        let mut next = HashMap::new();
        for ((l, r), n) in pairs {
            if let Some(&m) = rules.get(&(l, r)) {
                for pair in [(l, m), (m, r)] {
                    let v = next.entry(pair).or_insert(0u128);
                    *v = v.checked_add(n).unwrap();
                }
            } else {
                let v = next.entry((l, r)).or_insert(0u128);
                *v = v.checked_add(n).unwrap();
            }
        }
        pairs = next;
    }
    let mut counts = HashMap::from([(template[0], 1u128)]);
    for ((_, r), n) in pairs {
        let v = counts.entry(r).or_default();
        *v = v.checked_add(n).unwrap();
    }
    counts.values().max().unwrap() - counts.values().min().unwrap()
}
fn day15(s: &str, p: u8) -> i128 {
    let a = grid(s);
    assert!(a.iter().flatten().all(|&v| v > 0));
    let k = if p == 1 { 1 } else { 5 };
    let (h, w) = (a.len() * k, a[0].len() * k);
    let mut dist = vec![u64::MAX; h * w];
    dist[0] = 0;
    let mut heap = BinaryHeap::from([Reverse((0u64, 0usize))]);
    while let Some(Reverse((cost, i))) = heap.pop() {
        if cost != dist[i] {
            continue;
        }
        if i == h * w - 1 {
            return i128::from(cost);
        }
        for (y, x) in neighbours(i / w, i % w, h, w) {
            let risk = (usize::from(a[y % a.len()][x % a[0].len()]) + y / a.len() + x / a[0].len()
                - 1)
                % 9
                + 1;
            let n = cost.checked_add(risk as u64).expect("path cost overflow");
            let j = y * w + x;
            if n < dist[j] {
                dist[j] = n;
                heap.push(Reverse((n, j)));
            }
        }
    }
    unreachable!()
}
struct Bits {
    bits: Vec<u8>,
    at: usize,
}
impl Bits {
    fn take(&mut self, n: usize) -> u128 {
        assert!(self.at + n <= self.bits.len(), "truncated packet");
        let mut v = 0;
        for _ in 0..n {
            v = v * 2 + u128::from(self.bits[self.at]);
            self.at += 1;
        }
        v
    }
    fn packet(&mut self) -> (u128, u128) {
        let mut version = self.take(3);
        let kind = self.take(3);
        if kind == 4 {
            let mut v = 0u128;
            loop {
                let more = self.take(1);
                v = v
                    .checked_mul(16)
                    .unwrap()
                    .checked_add(self.take(4))
                    .unwrap();
                if more == 0 {
                    return (version, v);
                }
            }
        }
        let mut args = Vec::new();
        if self.take(1) == 0 {
            let length = self.take(15) as usize;
            let end = self.at + length;
            assert!(end <= self.bits.len());
            while self.at < end {
                let (ver, v) = self.packet();
                version += ver;
                args.push(v);
            }
            assert_eq!(self.at, end, "operator length mismatch");
        } else {
            let n = self.take(11);
            for _ in 0..n {
                let (ver, v) = self.packet();
                version += ver;
                args.push(v);
            }
        }
        assert!(!args.is_empty(), "empty operator");
        let v = match kind {
            0 => args
                .iter()
                .try_fold(0u128, |a, b| a.checked_add(*b))
                .unwrap(),
            1 => args
                .iter()
                .try_fold(1u128, |a, b| a.checked_mul(*b))
                .unwrap(),
            2 => *args.iter().min().unwrap(),
            3 => *args.iter().max().unwrap(),
            5..=7 => {
                assert_eq!(args.len(), 2, "comparison arity");
                u128::from(match kind {
                    5 => args[0] > args[1],
                    6 => args[0] < args[1],
                    _ => args[0] == args[1],
                })
            }
            _ => unreachable!(),
        };
        (version, v)
    }
}
fn day16(s: &str, p: u8) -> u128 {
    let mut bits = Bits {
        bits: s
            .trim()
            .chars()
            .flat_map(|c| {
                let v = c.to_digit(16).expect("invalid hex");
                (0..4).rev().map(move |i| ((v >> i) & 1) as u8)
            })
            .collect(),
        at: 0,
    };
    let (v, n) = bits.packet();
    assert!(
        bits.bits[bits.at..].iter().all(|&b| b == 0),
        "nonzero trailing data"
    );
    if p == 1 {
        v
    } else {
        n
    }
}
fn day17(s: &str, p: u8) -> i128 {
    let rest = s
        .trim()
        .strip_prefix("target area: x=")
        .expect("invalid target prefix");
    let (x, y) = rest.split_once(", y=").expect("invalid target axes");
    let (xl, xh) = interval(x);
    let (yl, yh) = interval(y);
    let (xl, xh, yl, yh) = (
        i128::from(xl),
        i128::from(xh),
        i128::from(yl),
        i128::from(yh),
    );
    let mut hits = HashSet::new();
    for vx in min(xl, 0)..=max(xh, 0) {
        let (mut x, mut v, mut t) = (0i128, vx, 0i128);
        let mut times = Vec::new();
        let mut tail = None;
        loop {
            t += 1;
            x += v;
            v -= v.signum();
            if (xl..=xh).contains(&x) {
                times.push(t);
                if v == 0 {
                    tail = Some(t);
                }
            }
            if v == 0 || (v > 0 && x > xh) || (v < 0 && x < xl) {
                break;
            }
        }
        if let Some(start) = tail {
            assert!(!(yl <= 0 && yh >= 0), "infinitely many trajectories");
            // At a nonzero height y, the integer flight time divides 2*y.
            let limit = 2 * max(yl.abs(), yh.abs());
            times.extend(start + 1..=limit);
        }
        for t in times {
            let base = triangular(t - 1);
            let lo = -(-yl.checked_add(base).expect("trajectory bound overflow")).div_euclid(t);
            let hi = yh
                .checked_add(base)
                .expect("trajectory bound overflow")
                .div_euclid(t);
            for vy in lo..=hi {
                hits.insert((vx, vy));
            }
        }
    }
    if p == 2 {
        hits.len() as i128
    } else {
        hits.iter()
            .map(|&(_, v)| if v > 0 { triangular(v) } else { 0 })
            .max()
            .expect("no trajectory")
    }
}
type Snail = Vec<(u128, u16)>;
fn snail(s: &str) -> Snail {
    fn read(b: &[u8], at: &mut usize, depth: u16, out: &mut Snail) {
        assert!(*at < b.len());
        if b[*at] == b'[' {
            *at += 1;
            read(
                b,
                at,
                depth.checked_add(1).expect("snailfish depth overflow"),
                out,
            );
            assert_eq!(b.get(*at), Some(&b','));
            *at += 1;
            read(
                b,
                at,
                depth.checked_add(1).expect("snailfish depth overflow"),
                out,
            );
            assert_eq!(b.get(*at), Some(&b']'));
            *at += 1;
        } else {
            let start = *at;
            while *at < b.len() && b[*at].is_ascii_digit() {
                *at += 1;
            }
            assert!(*at > start);
            out.push((
                std::str::from_utf8(&b[start..*at])
                    .unwrap()
                    .parse()
                    .unwrap(),
                depth,
            ));
        }
    }
    let mut out = Vec::new();
    let mut at = 0;
    read(s.as_bytes(), &mut at, 0, &mut out);
    assert_eq!(at, s.len());
    out
}
fn add_snail(a: &Snail, b: &Snail) -> Snail {
    let mut c: Snail = a
        .iter()
        .chain(b)
        .map(|&(v, d)| (v, d.checked_add(1).expect("snailfish depth overflow")))
        .collect();
    loop {
        if let Some(i) =
            (0..c.len().saturating_sub(1)).find(|&i| c[i].1 > 4 && c[i].1 == c[i + 1].1)
        {
            let (l, d) = c[i];
            let r = c[i + 1].0;
            if i > 0 {
                c[i - 1].0 = c[i - 1].0.checked_add(l).unwrap();
            }
            if i + 2 < c.len() {
                c[i + 2].0 = c[i + 2].0.checked_add(r).unwrap();
            }
            c[i] = (0, d - 1);
            c.remove(i + 1);
            continue;
        }
        if let Some(i) = c.iter().position(|&(v, _)| v >= 10) {
            let (v, d) = c[i];
            let depth = d.checked_add(1).expect("snailfish depth overflow");
            c[i] = (v / 2, depth);
            c.insert(i + 1, (v - v / 2, depth));
            continue;
        }
        break;
    }
    c
}
fn magnitude(a: &Snail) -> u128 {
    let mut stack: Snail = Vec::new();
    for &x in a {
        stack.push(x);
        while stack.len() >= 2 && stack[stack.len() - 1].1 == stack[stack.len() - 2].1 {
            let (r, d) = stack.pop().unwrap();
            let (l, _) = stack.pop().unwrap();
            assert!(d > 0);
            stack.push((
                l.checked_mul(3)
                    .unwrap()
                    .checked_add(r.checked_mul(2).unwrap())
                    .unwrap(),
                d - 1,
            ));
        }
    }
    assert_eq!(stack.len(), 1);
    assert_eq!(stack[0].1, 0);
    stack[0].0
}
fn day18(s: &str, p: u8) -> u128 {
    let a: Vec<_> = lines(s).into_iter().map(snail).collect();
    assert!(!a.is_empty());
    if p == 1 {
        magnitude(&a[1..].iter().fold(a[0].clone(), |x, y| add_snail(&x, y)))
    } else {
        assert!(a.len() >= 2);
        (0..a.len())
            .flat_map(|i| (0..a.len()).filter(move |&j| j != i).map(move |j| (i, j)))
            .map(|(i, j)| magnitude(&add_snail(&a[i], &a[j])))
            .max()
            .unwrap()
    }
}
type Point = [i64; 3];
fn rotations(p: Point) -> Vec<Point> {
    let mut out = Vec::new();
    for perm in [
        [0, 1, 2],
        [0, 2, 1],
        [1, 0, 2],
        [1, 2, 0],
        [2, 0, 1],
        [2, 1, 0],
    ] {
        let inversions = (0..3)
            .flat_map(|i| (i + 1..3).map(move |j| (i, j)))
            .filter(|&(i, j)| perm[i] > perm[j])
            .count();
        for x in [-1, 1] {
            for y in [-1, 1] {
                for z in [-1, 1] {
                    if x * y * z == if inversions % 2 == 0 { 1 } else { -1 } {
                        out.push([
                            p[perm[0]].checked_mul(x).expect("rotation overflow"),
                            p[perm[1]].checked_mul(y).expect("rotation overflow"),
                            p[perm[2]].checked_mul(z).expect("rotation overflow"),
                        ]);
                    }
                }
            }
        }
    }
    out
}
fn day19(s: &str, p: u8) -> i128 {
    let mut scanners: Vec<Vec<Point>> = Vec::new();
    for line in lines(s) {
        if line.starts_with("--- scanner ") && line.ends_with(" ---") {
            line[12..line.len() - 4]
                .parse::<usize>()
                .expect("invalid scanner identifier");
            scanners.push(Vec::new());
        } else {
            let a = csv(line);
            assert_eq!(a.len(), 3);
            scanners
                .last_mut()
                .expect("scanner header")
                .push([a[0], a[1], a[2]]);
        }
    }
    assert!(!scanners.is_empty());
    for a in &scanners {
        assert!(!a.is_empty() && a.iter().copied().collect::<HashSet<_>>().len() == a.len());
    }
    let mut known: HashSet<Point> = scanners.remove(0).into_iter().collect();
    let mut positions = vec![[0, 0, 0]];
    while !scanners.is_empty() {
        let mut found = None;
        'scanner: for (i, scanner) in scanners.iter().enumerate() {
            for r in 0..24 {
                let rotated: Vec<_> = scanner.iter().map(|&p| rotations(p)[r]).collect();
                let mut shifts = HashMap::new();
                for a in &known {
                    for b in &rotated {
                        let d = [
                            a[0].checked_sub(b[0]).expect("translation overflow"),
                            a[1].checked_sub(b[1]).expect("translation overflow"),
                            a[2].checked_sub(b[2]).expect("translation overflow"),
                        ];
                        let count = shifts.entry(d).or_insert(0usize);
                        *count += 1;
                        if *count >= 12 {
                            let moved: Vec<_> = rotated
                                .iter()
                                .map(|b| {
                                    [
                                        b[0].checked_add(d[0]).expect("beacon coordinate overflow"),
                                        b[1].checked_add(d[1]).expect("beacon coordinate overflow"),
                                        b[2].checked_add(d[2]).expect("beacon coordinate overflow"),
                                    ]
                                })
                                .collect();
                            if moved.iter().filter(|p| known.contains(*p)).count() >= 12 {
                                found = Some((i, d, moved));
                                break 'scanner;
                            }
                        }
                    }
                }
            }
        }
        let (i, d, moved) =
            found.expect("scanners cannot be aligned with twelve overlapping beacons");
        known.extend(moved);
        positions.push(d);
        scanners.remove(i);
    }
    if p == 1 {
        known.len() as i128
    } else {
        positions
            .iter()
            .flat_map(|a| {
                positions.iter().map(move |b| {
                    (0..3)
                        .map(|i| (i128::from(a[i]) - i128::from(b[i])).abs())
                        .sum()
                })
            })
            .max()
            .unwrap()
    }
}
fn enhance(s: &str, steps: usize) -> usize {
    let a = lines(s);
    assert!(a.len() >= 2 && a[0].len() == 512 && a[0].bytes().all(|b| b == b'.' || b == b'#'));
    let alg = a[0].as_bytes();
    let w = a[1].len();
    assert!(
        w > 0
            && a[1..]
                .iter()
                .all(|r| r.len() == w && r.bytes().all(|b| b == b'.' || b == b'#'))
    );
    let mut pixels: HashSet<(i64, i64)> = a[1..]
        .iter()
        .enumerate()
        .flat_map(|(y, r)| {
            r.bytes()
                .enumerate()
                .filter(|&(_, c)| c == b'#')
                .map(move |(x, _)| (x as i64, y as i64))
        })
        .collect();
    let mut bg = false;
    for _ in 0..steps {
        let newbg = alg[if bg { 511 } else { 0 }] == b'#';
        let mut next = HashSet::new();
        if !pixels.is_empty() {
            let x0 = pixels.iter().map(|p| p.0).min().unwrap() - 1;
            let x1 = pixels.iter().map(|p| p.0).max().unwrap() + 1;
            let y0 = pixels.iter().map(|p| p.1).min().unwrap() - 1;
            let y1 = pixels.iter().map(|p| p.1).max().unwrap() + 1;
            for y in y0..=y1 {
                for x in x0..=x1 {
                    let mut index = 0;
                    for dy in -1..=1 {
                        for dx in -1..=1 {
                            index =
                                index * 2 + usize::from(bg ^ pixels.contains(&(x + dx, y + dy)));
                        }
                    }
                    if (alg[index] == b'#') != newbg {
                        next.insert((x, y));
                    }
                }
            }
        }
        pixels = next;
        bg = newbg;
    }
    assert!(!bg, "infinite final lit pixel count");
    pixels.len()
}
fn day21(s: &str, p: u8) -> u128 {
    let a = lines(s);
    assert_eq!(a.len(), 2);
    let mut pos = [0usize; 2];
    for i in 0..2 {
        let (_, v) = a[i].rsplit_once(':').unwrap();
        pos[i] = v.trim().parse::<usize>().unwrap();
        assert!((1..=10).contains(&pos[i]));
        pos[i] -= 1;
    }
    if p == 1 {
        let (mut scores, mut die, mut rolls, mut turn) = ([0usize; 2], 0usize, 0usize, 0usize);
        loop {
            let mut n = 0;
            for _ in 0..3 {
                die = die % 100 + 1;
                n += die;
                rolls += 1;
            }
            pos[turn] = (pos[turn] + n) % 10;
            scores[turn] += pos[turn] + 1;
            if scores[turn] >= 1000 {
                return (scores[1 - turn] * rolls) as u128;
            }
            turn = 1 - turn;
        }
    }
    fn wins(
        a: u8,
        b: u8,
        sa: u8,
        sb: u8,
        memo: &mut HashMap<(u8, u8, u8, u8), (u128, u128)>,
    ) -> (u128, u128) {
        if sb >= 21 {
            return (0, 1);
        }
        if let Some(&v) = memo.get(&(a, b, sa, sb)) {
            return v;
        }
        let mut result = (0u128, 0u128);
        for (sum, count) in [(3, 1u128), (4, 3), (5, 6), (6, 7), (7, 6), (8, 3), (9, 1)] {
            let n = (a + sum) % 10;
            let (x, y) = wins(b, n, sb, sa + n + 1, memo);
            result.0 = result.0.checked_add(y.checked_mul(count).unwrap()).unwrap();
            result.1 = result.1.checked_add(x.checked_mul(count).unwrap()).unwrap();
        }
        memo.insert((a, b, sa, sb), result);
        result
    }
    let (a, b) = wins(pos[0] as u8, pos[1] as u8, 0, 0, &mut HashMap::new());
    max(a, b)
}
#[derive(Clone, Copy, PartialEq, Eq, Hash)]
struct Cuboid {
    lo: [i64; 3],
    hi: [i64; 3],
}
impl Cuboid {
    fn intersect(self, b: Self) -> Option<Self> {
        let mut c = self;
        for i in 0..3 {
            c.lo[i] = max(c.lo[i], b.lo[i]);
            c.hi[i] = min(c.hi[i], b.hi[i]);
            if c.lo[i] > c.hi[i] {
                return None;
            }
        }
        Some(c)
    }
    fn volume(self) -> i128 {
        (0..3)
            .map(|i| i128::from(self.hi[i]) - i128::from(self.lo[i]) + 1)
            .try_fold(1i128, |a, b| a.checked_mul(b))
            .expect("cuboid volume exceeds i128")
    }
}
fn day22(s: &str, p: u8) -> i128 {
    // Equal intersections must coalesce rather than double on repeated instructions.
    let mut terms: HashMap<Cuboid, i128> = HashMap::new();
    for line in lines(s) {
        let (on, rest) = if let Some(rest) = line.strip_prefix("on ") {
            (true, rest)
        } else {
            (
                false,
                line.strip_prefix("off ").expect("invalid reboot operation"),
            )
        };
        let axes: Vec<_> = rest.split(',').collect();
        assert_eq!(axes.len(), 3);
        let mut a = Vec::new();
        for (axis, prefix) in axes.iter().zip(["x=", "y=", "z="]) {
            let (lo, hi) = interval(axis.strip_prefix(prefix).expect("invalid reboot axis"));
            a.extend([lo, hi]);
        }
        let mut c = Cuboid {
            lo: [a[0], a[2], a[4]],
            hi: [a[1], a[3], a[5]],
        };
        assert!((0..3).all(|i| c.lo[i] <= c.hi[i]));
        if p == 1 {
            if let Some(clipped) = c.intersect(Cuboid {
                lo: [-50; 3],
                hi: [50; 3],
            }) {
                c = clipped;
            } else {
                continue;
            }
        }
        let mut extra: HashMap<Cuboid, i128> = HashMap::new();
        for (&b, &sign) in &terms {
            if let Some(i) = b.intersect(c) {
                let coefficient = extra.entry(i).or_default();
                *coefficient = coefficient
                    .checked_sub(sign)
                    .expect("cuboid coefficient overflow");
            }
        }
        if on {
            let coefficient = extra.entry(c).or_default();
            *coefficient = coefficient
                .checked_add(1)
                .expect("cuboid coefficient overflow");
        }
        for (c, sign) in extra {
            let coefficient = terms.entry(c).or_default();
            *coefficient = coefficient
                .checked_add(sign)
                .expect("cuboid coefficient overflow");
        }
        terms.retain(|_, coefficient| *coefficient != 0);
    }
    terms
        .iter()
        .map(|(c, n)| c.volume().checked_mul(*n).unwrap())
        .try_fold(0i128, |a, b| a.checked_add(b))
        .expect("reboot total exceeds i128")
}
fn day23(s: &str, p: u8) -> u64 {
    let rows = lines(s);
    let hall_index = rows
        .iter()
        .position(|r| {
            r.len() == 13
                && r.as_bytes()[1..12]
                    .iter()
                    .all(|&c| c == b'.' || (b'A'..=b'D').contains(&c))
        })
        .expect("hallway");
    let hall = rows[hall_index];
    let mut rooms: Vec<Vec<u8>> = rows[hall_index + 1..]
        .iter()
        .filter_map(|r| {
            let first = match r.len() {
                13 => 3,
                9 => 1,
                _ => return None,
            };
            if r.as_bytes()[first] == b'#' {
                return None;
            }
            Some(
                (0..4)
                    .map(|i| {
                        let c = r.as_bytes()[first + 2 * i];
                        assert!(c == b'.' || (b'A'..=b'D').contains(&c));
                        if c == b'.' {
                            0
                        } else {
                            c - b'A' + 1
                        }
                    })
                    .collect(),
            )
        })
        .collect();
    assert!(rooms.len() == 2 || rooms.len() == 4);
    if p == 2 && rooms.len() == 2 {
        rooms.insert(1, vec![4, 3, 2, 1]);
        rooms.insert(2, vec![4, 2, 1, 3]);
    }
    let depth = rooms.len();
    let mut start = vec![0u8; 11 + 4 * depth];
    for (i, c) in hall.as_bytes()[1..12].iter().enumerate() {
        if *c != b'.' {
            start[i] = *c - b'A' + 1;
        }
    }
    for r in 0..4 {
        for d in 0..depth {
            start[11 + r * depth + d] = rooms[d][r];
        }
    }
    let doors = [2usize, 4, 6, 8];
    let stops = [0usize, 1, 3, 5, 7, 9, 10];
    assert!(doors.iter().all(|&i| start[i] == 0));
    for t in 1..=4 {
        assert_eq!(start.iter().filter(|&&v| v == t).count(), depth);
    }
    for r in 0..4 {
        let mut occupied = false;
        for d in 0..depth {
            let v = start[11 + r * depth + d];
            if v != 0 {
                occupied = true;
            } else {
                assert!(!occupied, "gap below an amphipod");
            }
        }
    }
    let mut goal = vec![0; start.len()];
    for r in 0..4 {
        for d in 0..depth {
            goal[11 + r * depth + d] = (r + 1) as u8;
        }
    }
    let mut best = HashMap::from([(start.clone(), 0u64)]);
    let mut heap = BinaryHeap::from([Reverse((0u64, start))]);
    let energy = [0u64, 1, 10, 100, 1000];
    while let Some(Reverse((cost, state))) = heap.pop() {
        if best[&state] != cost {
            continue;
        }
        if state == goal {
            return cost;
        }
        let clear = |a: usize, b: usize| {
            if a < b {
                (a + 1..=b).all(|i| state[i] == 0)
            } else {
                (b..a).all(|i| state[i] == 0)
            }
        };
        let mut moves = Vec::new();
        for &h in &stops {
            let t = state[h] as usize;
            if t == 0 {
                continue;
            }
            let r = t - 1;
            let room = &state[11 + r * depth..11 + (r + 1) * depth];
            if room.iter().all(|&v| v == 0 || v as usize == t) && clear(h, doors[r]) {
                if let Some(d) = room.iter().rposition(|&v| v == 0) {
                    moves.push((
                        h,
                        11 + r * depth + d,
                        (h.abs_diff(doors[r]) + d + 1) as u64 * energy[t],
                    ));
                }
            }
        }
        for r in 0..4 {
            let room = &state[11 + r * depth..11 + (r + 1) * depth];
            if let Some(d) = room.iter().position(|&v| v != 0) {
                let t = room[d] as usize;
                if t == r + 1 && room[d..].iter().all(|&v| v as usize == t) {
                    continue;
                }
                for &h in &stops {
                    if clear(doors[r], h) {
                        moves.push((
                            11 + r * depth + d,
                            h,
                            (h.abs_diff(doors[r]) + d + 1) as u64 * energy[t],
                        ));
                    }
                }
            }
        }
        for (from, to, n) in moves {
            let mut next = state.clone();
            next[to] = next[from];
            next[from] = 0;
            let n = cost.checked_add(n).expect("amphipod cost overflow");
            if n < *best.get(&next).unwrap_or(&u64::MAX) {
                best.insert(next.clone(), n);
                heap.push(Reverse((n, next)));
            }
        }
    }
    panic!("no amphipod solution")
}
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum Arg {
    Reg(usize),
    Lit(i128),
}
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
struct Instruction {
    op: u8,
    r: usize,
    arg: Arg,
}
fn alu_parse(s: &str) -> Vec<Instruction> {
    fn reg(s: &str) -> usize {
        match s {
            "w" => 0,
            "x" => 1,
            "y" => 2,
            "z" => 3,
            _ => panic!("invalid register"),
        }
    }
    lines(s)
        .iter()
        .map(|line| {
            let a: Vec<_> = line.split_whitespace().collect();
            assert!(a.len() == 2 || a.len() == 3);
            let op = match a[0] {
                "inp" => 0,
                "add" => 1,
                "mul" => 2,
                "div" => 3,
                "mod" => 4,
                "eql" => 5,
                _ => panic!("invalid ALU operation"),
            };
            assert_eq!(a.len(), if op == 0 { 2 } else { 3 });
            Instruction {
                op,
                r: reg(a[1]),
                arg: if op == 0 {
                    Arg::Lit(0)
                } else if ["w", "x", "y", "z"].contains(&a[2]) {
                    Arg::Reg(reg(a[2]))
                } else {
                    Arg::Lit(a[2].parse().unwrap())
                },
            }
        })
        .collect()
}
fn alu_run(program: &[Instruction], mut state: [i128; 4], digits: &[u8]) -> Option<[i128; 4]> {
    let mut at = 0;
    for &Instruction { op, r, arg } in program {
        let b = match arg {
            Arg::Reg(i) => state[i],
            Arg::Lit(v) => v,
        };
        state[r] = match op {
            0 => {
                let v = *digits.get(at)?;
                assert!((1..=9).contains(&v), "ALU input digit outside 1..9");
                at += 1;
                i128::from(v)
            }
            1 => state[r].checked_add(b).expect("ALU addition exceeds i128"),
            2 => state[r]
                .checked_mul(b)
                .expect("ALU multiplication exceeds i128"),
            3 => {
                if b == 0 {
                    return None;
                }
                state[r].checked_div(b).expect("ALU division exceeds i128")
            }
            4 => {
                if state[r] < 0 || b <= 0 {
                    return None;
                }
                state[r] % b
            }
            5 => i128::from(state[r] == b),
            _ => unreachable!(),
        };
    }
    if at != digits.len() {
        return None;
    }
    Some(state)
}
fn monad(program: &[Instruction], largest: bool) -> Option<String> {
    if program.is_empty() || program.len() % 18 != 0 {
        return None;
    }
    let n = program.len() / 18;
    let mut params = Vec::new();
    for block in program.chunks(18) {
        let a = match block[4].arg {
            Arg::Lit(v) => v,
            _ => return None,
        };
        let b = match block[5].arg {
            Arg::Lit(v) => v,
            _ => return None,
        };
        let c = match block[15].arg {
            Arg::Lit(v) => v,
            _ => return None,
        };
        let expected=alu_parse(&format!("inp w\nmul x 0\nadd x z\nmod x 26\ndiv z {a}\nadd x {b}\neql x w\neql x 0\nmul y 0\nadd y 25\nmul y x\nadd y 1\nmul z y\nmul y 0\nadd y w\nadd y {c}\nmul y x\nadd z y"));
        if block != expected.as_slice()
            || !(0..=16).contains(&c)
            || !((a == 1 && b > 9 && b <= i128::MAX - 25) || (a == 26 && (-25..=0).contains(&b)))
        {
            return None;
        }
        params.push((a, b, c));
    }
    // Validated blocks push nonzero base-26 digits, so successful pops give exact constraints.
    let mut stack = Vec::new();
    let mut digits = vec![0u8; n];
    for (i, (a, b, c)) in params.into_iter().enumerate() {
        if a == 1 {
            stack.push((i, c));
        } else {
            let (j, v) = stack.pop()?;
            let delta = v + b;
            let choices: Vec<i128> = if largest {
                (1..=9).rev().collect()
            } else {
                (1..=9).collect()
            };
            let d = choices
                .into_iter()
                .find(|&d| (1..=9).contains(&(d + delta)))?;
            digits[j] = d as u8;
            digits[i] = (d + delta) as u8;
        }
    }
    if !stack.is_empty() {
        return None;
    }
    if alu_run(program, [0; 4], &digits)?[3] != 0 {
        return None;
    }
    Some(digits.into_iter().map(|d| char::from(b'0' + d)).collect())
}
fn day24(s: &str, p: u8) -> String {
    let program = alu_parse(s);
    if let Some(v) = monad(&program, p == 1) {
        return v;
    }
    let mut states = HashMap::from([([0i128; 4], String::new())]);
    let mut at = 0;
    while at < program.len() {
        if program[at].op != 0 {
            let end = (at..program.len())
                .find(|&i| program[i].op == 0)
                .unwrap_or(program.len());
            let mut next = HashMap::new();
            for (state, prefix) in states {
                if let Some(state) = alu_run(&program[at..end], state, &[]) {
                    next.insert(state, prefix);
                }
            }
            states = next;
            at = end;
            continue;
        }
        let end = (at + 1..program.len())
            .find(|&i| program[i].op == 0)
            .unwrap_or(program.len());
        let mut next: HashMap<[i128; 4], String> = HashMap::new();
        for (state, prefix) in states {
            for d in 1..=9 {
                if let Some(state) = alu_run(&program[at..end], state, &[d]) {
                    let value = format!("{prefix}{d}");
                    let old = next.entry(state).or_insert_with(|| value.clone());
                    if (p == 1 && value > *old) || (p == 2 && value < *old) {
                        *old = value;
                    }
                }
            }
        }
        states = next;
        at = end;
    }
    let best = states
        .into_iter()
        .filter(|(s, _)| s[3] == 0)
        .map(|(_, v)| v)
        .reduce(|a, b| {
            if (p == 1 && a > b) || (p == 2 && a < b) {
                a
            } else {
                b
            }
        })
        .expect("no valid model number");
    assert!(!best.is_empty());
    assert_eq!(
        alu_run(
            &program,
            [0; 4],
            &best.bytes().map(|b| b - b'0').collect::<Vec<_>>()
        )
        .unwrap()[3],
        0
    );
    best
}
fn day25(s: &str) -> i128 {
    let a = lines(s);
    assert!(!a.is_empty() && !a[0].is_empty());
    let (h, w) = (a.len(), a[0].len());
    assert!(a
        .iter()
        .all(|r| r.len() == w && r.bytes().all(|c| matches!(c, b'.' | b'>' | b'v'))));
    let mut state: Vec<u8> = a.concat().into_bytes();
    let mut seen = HashSet::new();
    seen.insert(state.clone());
    for step in 1.. {
        let mut next = state.clone();
        let mut moved = false;
        for y in 0..h {
            for x in 0..w {
                let (i, j) = (y * w + x, y * w + (x + 1) % w);
                if state[i] == b'>' && state[j] == b'.' {
                    next[i] = b'.';
                    next[j] = b'>';
                    moved = true;
                }
            }
        }
        state = next;
        let mut next = state.clone();
        for y in 0..h {
            for x in 0..w {
                let (i, j) = (y * w + x, ((y + 1) % h) * w + x);
                if state[i] == b'v' && state[j] == b'.' {
                    next[i] = b'.';
                    next[j] = b'v';
                    moved = true;
                }
            }
        }
        if !moved {
            return step;
        }
        state = next;
        assert!(seen.insert(state.clone()), "nonsettling sea-cucumber cycle");
    }
    unreachable!()
}

#[inline(always)]
pub fn solve(day: u8, part: u8, s: &str) -> String {
    assert!((1..=2).contains(&part));
    match day {
        1 => day01(s, part).to_string(),
        2 => day02(s, part).to_string(),
        3 => day03(s, part).to_string(),
        4 => day04(s, part).to_string(),
        5 => day05(s, part).to_string(),
        6 => fish(s, if part == 1 { 80 } else { 256 }).to_string(),
        7 => day07(s, part).to_string(),
        8 => day08(s, part).to_string(),
        9 => day09(s, part).to_string(),
        10 => day10(s, part).to_string(),
        11 => day11(s, part).to_string(),
        12 => day12(s, part).to_string(),
        13 => day13(s, part),
        14 => polymer(s, if part == 1 { 10 } else { 40 }).to_string(),
        15 => day15(s, part).to_string(),
        16 => day16(s, part).to_string(),
        17 => day17(s, part).to_string(),
        18 => day18(s, part).to_string(),
        19 => day19(s, part).to_string(),
        20 => enhance(s, if part == 1 { 2 } else { 50 }).to_string(),
        21 => day21(s, part).to_string(),
        22 => day22(s, part).to_string(),
        23 => day23(s, part).to_string(),
        24 => day24(s, part),
        25 => {
            assert_eq!(part, 1);
            day25(s).to_string()
        }
        _ => panic!("invalid day"),
    }
}
#[inline(always)]
pub fn check(day: u8) {
    match day {
        1 => {
            assert_eq!(day01("1\n2\n3\n4", 1), 3);
            assert_eq!(day01("1\n2\n3\n4", 2), 1);
        }
        2 => {
            let s = "forward 5\ndown 5\nforward 8\nup 3\ndown 8\nforward 2";
            assert_eq!(day02(s, 1), 150);
            assert_eq!(day02(s, 2), 900);
        }
        3 => {
            let s="00100\n11110\n10110\n10111\n10101\n01111\n00111\n11100\n10000\n11001\n00010\n01010";
            assert_eq!(day03(s, 1), 198);
            assert_eq!(day03(s, 2), 230);
            assert_eq!(day03("1\n1", 2), 1);
        }
        4 => {
            let s="1,2,3,4,5\n\n1 2 3 4 5\n6 7 8 9 10\n11 12 13 14 15\n16 17 18 19 20\n21 22 23 24 25";
            assert_eq!(day04(s, 1), 1550);
            assert_eq!(day04(s, 2), 1550);
        }
        5 => {
            assert_eq!(day05("0,0 -> 2,0\n1,0 -> 1,2", 1), 1);
            assert_eq!(day05("0,0 -> 2,2\n2,0 -> 0,2", 2), 1);
        }
        6 => {
            assert_eq!(fish("3,4,3,1,2", 18), 26);
            assert_eq!(fish("3,4,3,1,2", 256), 26984457539);
        }
        7 => {
            assert_eq!(day07("16,1,2,0,4,2,7,1,2,14", 1), 37);
            assert_eq!(day07("16,1,2,0,4,2,7,1,2,14", 2), 168);
        }
        8 => {
            let s="acedgfb cdfbe gcdfa fbcad dab cefabd cdfgeb eafb cagedb ab | cdfeb fcadb cdfeb cdbaf";
            assert_eq!(day08(s, 1), 0);
            assert_eq!(day08(s, 2), 5353);
        }
        9 => {
            let s = "2199943210\n3987894921\n9856789892\n8767896789\n9899965678";
            assert_eq!(day09(s, 1), 15);
            assert_eq!(day09(s, 2), 1134);
            assert_eq!(day09("01221012210", 1), 3);
            assert_eq!(day09("01221012210", 2), 45);
        }
        10 => {
            assert_eq!(day10("{([(<{}[<>[]}>{[]{[(<()>", 1), 1197);
            assert_eq!(day10("[({(<(())[]>[[{[]{<()<>>", 2), 288957);
        }
        11 => {
            assert_eq!(day11("0", 1), 10);
            assert_eq!(day11("0", 2), 10);
        }
        12 => {
            let s = "start-A\nstart-b\nA-c\nA-b\nb-d\nA-end\nb-end";
            assert_eq!(day12(s, 1), 10);
            assert_eq!(day12(s, 2), 36);
            assert_eq!(day12("start-A\nA-B\nstart-end", 2), 1);
        }
        13 => {
            assert_eq!(day13("0,0\n2,0\n\nfold along x=1", 1), "1");
            assert_eq!(day13("0,0\n2,0\n\nfold along x=1", 2), "#");
        }
        14 => {
            assert_eq!(polymer("AB\n\nAB -> A", 10), 10);
            assert_eq!(polymer("AB\n\nAB -> A", 40), 40);
        }
        15 => {
            assert_eq!(day15("12\n11", 1), 2);
            assert_eq!(day15("8", 2), 37);
        }
        16 => {
            assert_eq!(day16("8A004A801A8002F478", 1), 16);
            assert_eq!(day16("9C0141080250320F1802104A08", 2), 1);
        }
        17 => {
            assert_eq!(day17("target area: x=20..30, y=-10..-5", 1), 45);
            assert_eq!(day17("target area: x=-30..-20, y=-10..-5", 2), 112);
            assert_eq!(day17("target area: x=1..1, y=1..1", 1), 1);
        }
        18 => {
            assert_eq!(magnitude(&snail("[[1,2],[[3,4],5]]")), 143);
            assert_eq!(
                magnitude(&add_snail(
                    &snail("[[[[4,3],4],4],[7,[[8,4],9]]]"),
                    &snail("[1,1]")
                )),
                1384
            );
            assert_eq!(day18("[1,1]\n[2,2]", 2), 40);
        }
        19 => {
            assert_eq!(
                rotations([1, 2, 3])
                    .into_iter()
                    .collect::<HashSet<_>>()
                    .len(),
                24
            );
            let mut s = String::from("--- scanner 0 ---\n");
            for i in 0..12 {
                s += &format!("{},{},{}\n", i, i * i, i * i * i);
            }
            s += "\n--- scanner 1 ---\n";
            for i in 0..12 {
                s += &format!("{},{},{}\n", i - 30, i * i - 20, i * i * i - 10);
            }
            assert_eq!(day19(&s, 1), 12);
            assert_eq!(day19(&s, 2), 60);
        }
        20 => {
            let s: String = (0..512)
                .map(|i| if i & 16 != 0 { '#' } else { '.' })
                .collect();
            let s = s + "\n\n.#.\n###\n...";
            assert_eq!(enhance(&s, 2), 4);
            assert_eq!(enhance(&s, 50), 4);
            let mut toggle = vec![b'.'; 512];
            toggle[0] = b'#';
            let toggle = String::from_utf8(toggle).unwrap() + "\n\n.";
            assert_eq!(enhance(&toggle, 2), 0);
        }
        21 => {
            let s = "Player 1 starting position: 4\nPlayer 2 starting position: 8";
            assert_eq!(day21(s, 1), 739785);
            assert_eq!(day21(s, 2), 444356092776315);
        }
        22 => {
            let s="on x=10..12,y=10..12,z=10..12\non x=11..13,y=11..13,z=11..13\noff x=9..11,y=9..11,z=9..11\non x=10..10,y=10..10,z=10..10";
            assert_eq!(day22(s, 1), 39);
            assert_eq!(day22(s, 2), 39);
            assert_eq!(day22(&"on x=0..1,y=0..1,z=0..1\n".repeat(200), 2), 8);
        }
        23 => {
            assert_eq!(
                day23(
                    "#############\n#...........#\n###A#B#C#D###\n  #A#B#C#D#\n  #########",
                    1
                ),
                0
            );
            assert_eq!(day23("#############\n#...........#\n###A#B#C#D###\n  #A#B#C#D#\n  #A#B#C#D#\n  #A#B#C#D#\n  #########",2),0);
            assert_eq!(
                day23(
                    "#############\n#A..........#\n###.#B#C#D###\n  #A#B#C#D#\n  #########",
                    1
                ),
                3
            );
        }
        24 => {
            assert_eq!(day24("inp z\nmod z 2", 1), "8");
            assert_eq!(day24("inp z\nmod z 2", 2), "2");
            assert_eq!(day24("add z 1\ninp x\nadd z x\nmod z 2", 1), "9");
            assert_eq!(day24("add z 1\ninp x\nadd z x\nmod z 2", 2), "1");
            assert_eq!(day24("inp x\ninp z\nmul x 3\neql z x\neql z 0", 1), "39");
        }
        25 => {
            assert_eq!(day25("...\n..."), 1);
            assert_eq!(day25(">>"), 1);
        }
        _ => panic!("invalid day"),
    }
}
