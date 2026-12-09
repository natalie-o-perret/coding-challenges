use num_bigint::BigInt;
use num_traits::{One, Zero};
fn modulo(x: BigInt, n: &BigInt) -> BigInt {
    ((x % n) + n) % n
}
fn inverse(a: BigInt, n: &BigInt) -> BigInt {
    let (mut r, mut s, mut t, mut u) = (n.clone(), modulo(a, n), BigInt::zero(), BigInt::one());
    while !s.is_zero() {
        let q = &r / &s;
        let nr = r - &q * &s;
        let nt = t - &q * &u;
        r = s;
        s = nr;
        t = u;
        u = nt;
    }
    assert_eq!(r, BigInt::one(), "shuffle is not invertible");
    modulo(t, n)
}
fn affine(text: &str, n: &BigInt) -> (BigInt, BigInt) {
    assert!(n > &BigInt::one(), "invalid deck size");
    let (mut a, mut b) = (BigInt::one(), BigInt::zero());
    for line in text.lines().filter(|l| !l.trim().is_empty()) {
        let (c, d) = if line == "deal into new stack" {
            (-BigInt::one(), -BigInt::one())
        } else if let Some(v) = line.strip_prefix("cut ") {
            (BigInt::one(), -v.parse::<BigInt>().unwrap())
        } else if let Some(v) = line.strip_prefix("deal with increment ") {
            let c = v.parse::<BigInt>().unwrap();
            inverse(c.clone(), n);
            (c, BigInt::zero())
        } else {
            panic!("unknown shuffle")
        };
        a = modulo(&c * a, n);
        b = modulo(c * b + d, n);
    }
    (a, b)
}
pub fn shuffle(text: &str, n: &BigInt, count: &BigInt, pos: &BigInt, backwards: bool) -> BigInt {
    assert!(count >= &BigInt::zero());
    let (mut a, mut b) = affine(text, n);
    let (mut c, mut d, mut e) = (BigInt::one(), BigInt::zero(), count.clone());
    while !e.is_zero() {
        if (&e & BigInt::one()).is_one() {
            c = modulo(&a * c, n);
            d = modulo(&a * d + &b, n);
        }
        let nb = modulo(&a * &b + &b, n);
        a = modulo(&a * &a, n);
        b = nb;
        e >>= 1;
    }
    modulo(
        if backwards {
            (pos - d) * inverse(c, n)
        } else {
            c * pos + d
        },
        n,
    )
}
pub fn answer(text: &str, part2: bool) -> BigInt {
    if part2 {
        shuffle(
            text,
            &119315717514047_i64.into(),
            &101741582076661_i64.into(),
            &2020.into(),
            true,
        )
    } else {
        shuffle(text, &10007.into(), &1.into(), &2019.into(), false)
    }
}
pub fn checks() {
    let s = "deal with increment 7\ndeal into new stack\ndeal into new stack";
    assert_eq!(
        (0..10)
            .map(|i| shuffle(s, &10.into(), &1.into(), &i.into(), true))
            .collect::<Vec<_>>(),
        [0, 3, 6, 9, 2, 5, 8, 1, 4, 7].map(BigInt::from)
    );
    assert_eq!(
        shuffle("cut -3", &10.into(), &7.into(), &4.into(), false),
        5.into()
    );
    assert_eq!(
        shuffle("cut -3", &10.into(), &7.into(), &5.into(), true),
        4.into()
    );
    let n = BigInt::from(10).pow(80) + 7;
    let cut = "123456789012345678901234567890".parse::<BigInt>().unwrap();
    assert_eq!(
        shuffle(&format!("cut {cut}"), &n, &11.into(), &42.into(), true),
        modulo(42 + 11 * cut, &n)
    );
}
