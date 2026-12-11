use std::collections::{BTreeMap, BTreeSet};
fn parse(source: &str) -> Vec<[i128; 9]> {
    let result: Vec<_> = source
        .lines()
        .map(|line| {
            let fields: Vec<_> = line.split(", ").collect();
            assert_eq!(fields.len(), 3, "Invalid particle");
            let mut particle = [0; 9];
            for (i, label) in ["p=<", "v=<", "a=<"].iter().enumerate() {
                let values: Vec<_> = fields[i]
                    .trim()
                    .strip_prefix(label)
                    .unwrap()
                    .strip_suffix('>')
                    .unwrap()
                    .split(',')
                    .map(|s| {
                        i128::from(
                            s.trim()
                                .parse::<i64>()
                                .expect("Coordinate outside signed 64-bit range"),
                        )
                    })
                    .collect();
                assert_eq!(values.len(), 3);
                for axis in 0..3 {
                    particle[3 * i + axis] = values[axis];
                }
            }
            particle
        })
        .collect();
    assert!(!result.is_empty());
    result
}
pub fn closest(source: &str) -> usize {
    parse(source)
        .iter()
        .enumerate()
        .min_by_key(|(_, p)| {
            let mut key = [0; 3];
            for axis in 0..3 {
                let (a, v, x) = (p[axis + 6], p[axis + 3], p[axis]);
                let sign = if a != 0 {
                    a.signum()
                } else if v != 0 {
                    v.signum()
                } else {
                    x.signum()
                };
                key[0] += sign * a;
                key[1] += sign * (a + 2 * v);
                key[2] += sign * 2 * x;
            }
            key
        })
        .unwrap()
        .0
}
fn roots(a: i128, b: i128, c: i128) -> Option<BTreeSet<i128>> {
    if a == 0 {
        if b == 0 {
            return if c == 0 { None } else { Some(BTreeSet::new()) };
        }
        return Some(if -c % b == 0 && -c / b >= 0 {
            BTreeSet::from([-c / b])
        } else {
            BTreeSet::new()
        });
    }
    let d = b
        .checked_mul(b)
        .and_then(|square| {
            a.checked_mul(c)
                .and_then(|product| product.checked_mul(4))
                .and_then(|product| square.checked_sub(product))
        })
        .expect("Collision discriminant outside signed 128-bit range");
    let mut result = BTreeSet::new();
    if d >= 0 {
        let root = d.isqrt();
        if root * root == d {
            for n in [-b - root, -b + root] {
                if n % (2 * a) == 0 && n / (2 * a) >= 0 {
                    result.insert(n / (2 * a));
                }
            }
        }
    }
    Some(result)
}
pub fn survivors(source: &str) -> usize {
    let particles = parse(source);
    let mut events = BTreeMap::<i128, Vec<(usize, usize)>>::new();
    for i in 0..particles.len() {
        for j in 0..i {
            let mut times: Option<BTreeSet<i128>> = None;
            for axis in 0..3 {
                let p = particles[i][axis] - particles[j][axis];
                let v = particles[i][axis + 3] - particles[j][axis + 3];
                let a = particles[i][axis + 6] - particles[j][axis + 6];
                if let Some(t) = roots(a, a + 2 * v, 2 * p) {
                    times = Some(match times {
                        None => t,
                        Some(previous) => previous.intersection(&t).copied().collect(),
                    });
                }
            }
            for time in times.unwrap_or(BTreeSet::from([0])) {
                events.entry(time).or_default().push((i, j));
            }
        }
    }
    let mut alive = vec![true; particles.len()];
    for pairs in events.values() {
        let mut removed = BTreeSet::new();
        for &(i, j) in pairs {
            if alive[i] && alive[j] {
                removed.insert(i);
                removed.insert(j);
            }
        }
        for i in removed {
            alive[i] = false;
        }
    }
    alive.into_iter().filter(|v| *v).count()
}
