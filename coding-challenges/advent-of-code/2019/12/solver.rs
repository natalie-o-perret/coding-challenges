pub fn parse(text: &str) -> Vec<[i64; 3]> {
    let moons: Vec<_> = text
        .lines()
        .filter(|l| !l.trim().is_empty())
        .map(|line| {
            let line = line
                .trim()
                .strip_prefix("<x=")
                .unwrap()
                .strip_suffix('>')
                .unwrap();
            let (x, rest) = line.split_once(", y=").expect("Invalid moon");
            let (y, z) = rest.split_once(", z=").expect("Invalid moon");
            [x.parse().unwrap(), y.parse().unwrap(), z.parse().unwrap()]
        })
        .collect();
    assert!(!moons.is_empty(), "No moons");
    moons
}

fn axis_step(p: &mut [i64], v: &mut [i64]) {
    for a in 0..p.len() {
        for b in 0..a {
            let d = if p[b] > p[a] {
                1
            } else if p[b] < p[a] {
                -1
            } else {
                0
            };
            v[a] = v[a].checked_add(d).unwrap();
            v[b] = v[b].checked_sub(d).unwrap();
        }
    }
    for (p, v) in p.iter_mut().zip(v) {
        *p = p.checked_add(*v).unwrap();
    }
}

pub fn energy(moons: &[[i64; 3]], steps: usize) -> i64 {
    let mut p: Vec<Vec<i64>> = (0..3)
        .map(|k| moons.iter().map(|p| p[k]).collect())
        .collect();
    let mut v = vec![vec![0; moons.len()]; 3];
    for _ in 0..steps {
        for k in 0..3 {
            axis_step(&mut p[k], &mut v[k]);
        }
    }
    (0..moons.len())
        .map(|m| {
            let potential: i64 = p.iter().map(|p| p[m].abs()).sum();
            let kinetic: i64 = v.iter().map(|v| v[m].abs()).sum();
            potential.checked_mul(kinetic).unwrap()
        })
        .sum()
}

fn gcd(a: u128, b: u128) -> u128 {
    if b == 0 {
        a
    } else {
        gcd(b, a % b)
    }
}
pub fn period(moons: &[[i64; 3]]) -> u128 {
    let mut result = 1u128;
    for k in 0..3 {
        let initial: Vec<_> = moons.iter().map(|p| p[k]).collect();
        let mut p = initial.clone();
        let mut v = vec![0; p.len()];
        let mut count = 0;
        loop {
            axis_step(&mut p, &mut v);
            count += 1;
            if p == initial && v.iter().all(|v| *v == 0) {
                break;
            }
        }
        result = (result / gcd(result, count)).checked_mul(count).unwrap();
    }
    result
}

pub fn solve(text: &str, part: u8) -> String {
    let p = parse(text);
    if part == 1 {
        energy(&p, 1000).to_string()
    } else {
        period(&p).to_string()
    }
}
pub fn self_test() {
    let p = parse("<x=-1, y=0, z=2>\n<x=2, y=-10, z=-7>\n<x=4, y=-8, z=8>\n<x=3, y=5, z=-1>");
    assert_eq!(energy(&p, 10), 179);
    assert_eq!(period(&p), 2772);
    assert_eq!(period(&[[0, 0, 0]]), 1);
}
