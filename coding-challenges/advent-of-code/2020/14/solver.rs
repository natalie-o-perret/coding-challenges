use std::collections::HashMap;
use std::convert::TryFrom;
pub fn solve(source: &str, part: u8) -> u128 {
    let mut mask: Option<&str> = None;
    let mut memory = HashMap::new();
    let mut writes = Vec::new();
    for line in source.trim().lines() {
        if let Some(s) = line.strip_prefix("mask = ") {
            assert!(s.len() == 36 && s.bytes().all(|c| b"01X".contains(&c)));
            mask = Some(s);
            continue;
        }
        let s = line.strip_prefix("mem[").expect("Invalid instruction");
        let (a, v) = s.split_once("] = ").expect("Invalid write");
        assert!(
            !a.is_empty()
                && !v.is_empty()
                && a.bytes().chain(v.bytes()).all(|c| c.is_ascii_digit())
        );
        let address: u64 = a.parse().unwrap();
        let value: u64 = v.parse().unwrap();
        assert!(address < 1 << 36 && value < 1 << 36);
        let (mut ones, mut fixed, mut keep) = (0u64, 0u64, 0u64);
        for c in mask.expect("Missing mask").bytes() {
            ones = ones * 2 + u64::from(c == b'1');
            fixed = fixed * 2 + u64::from(c != b'X');
            keep = keep * 2 + u64::from(c != b'0');
        }
        if part == 1 {
            memory.insert(address, (value & keep) | ones);
        } else {
            writes.push((fixed, (address | ones) & fixed, value));
        }
    }
    assert!(mask.is_some());
    if part == 1 {
        return memory.values().map(|&v| v as u128).sum();
    }
    let mut covered: HashMap<(u64, u64), i128> = HashMap::new();
    let mut total = 0i128;
    for (fixed, bits, value) in writes.into_iter().rev() {
        let mut size = 1i128 << (36 - fixed.count_ones());
        let mut updates = HashMap::from([((fixed, bits), 1i128)]);
        for (&(f, b), &sign) in &covered {
            if (bits ^ b) & fixed & f != 0 {
                continue;
            }
            let cube = (fixed | f, bits | b);
            size -= sign * (1i128 << (36 - cube.0.count_ones()));
            *updates.entry(cube).or_default() -= sign;
        }
        total = total
            .checked_add((value as i128).checked_mul(size).unwrap())
            .unwrap();
        for (cube, sign) in updates {
            *covered.entry(cube).or_default() += sign;
        }
        covered.retain(|_, s| *s != 0);
    }
    u128::try_from(total).unwrap()
}
pub fn check() {
    assert_eq!(
        solve(
            "mask = XXXXXXXXXXXXXXXXXXXXXXXXXXXXX1XXXX0X\nmem[8] = 11\nmem[7] = 101\nmem[8] = 0",
            1
        ),
        165
    );
    assert_eq!(solve("mask = 000000000000000000000000000000X1001X\nmem[42] = 100\nmask = 00000000000000000000000000000000X0XX\nmem[26] = 1",2),208);
    assert_eq!(
        solve("mask = XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX\nmem[0] = 2", 2),
        2u128 << 36
    );
}
