use std::convert::TryFrom;

fn gcd(mut a: u128, mut b: u128) -> u128 {
    while b != 0 {
        (a, b) = (b, a % b);
    }
    a
}
pub fn solve(source: &str, part: usize) -> i64 {
    let layers: Vec<(u64, u64, u64)> = source
        .trim()
        .lines()
        .map(|line| {
            let (d, r) = line.trim().split_once(": ").expect("invalid layer");
            let d = d.parse::<u64>().unwrap();
            let r = r.parse::<u64>().unwrap();
            assert!(r > 0);
            (d, (r - 1).checked_mul(2).unwrap(), r)
        })
        .collect();
    if part == 1 {
        return i64::try_from(
            layers
                .iter()
                .filter(|&&(d, p, _)| p == 0 || d % p == 0)
                .map(|&(d, _, r)| d.checked_mul(r).unwrap())
                .fold(0u64, |sum, term| sum.checked_add(term).unwrap()),
        )
        .unwrap();
    }
    if layers.iter().any(|&(_, p, _)| p == 0) {
        return -1;
    }
    let period = layers.iter().try_fold(1u128, |a, &(_, p, _)| {
        (a / gcd(a, p as u128)).checked_mul(p as u128)
    });
    for delay in 0..=i64::MAX as u64 {
        if period == Some(delay as u128) {
            return -1;
        }
        if layers
            .iter()
            .all(|&(d, p, _)| ((delay as u128 + d as u128) % p as u128) != 0)
        {
            return delay as i64;
        }
    }
    panic!("delay exceeds supported integer range")
}
