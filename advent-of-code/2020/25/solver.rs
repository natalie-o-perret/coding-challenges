const MODULUS: u64 = 20201227;
pub fn solve(source: &str, _part: u8) -> String {
    let keys: Vec<u64> = source
        .split_whitespace()
        .map(|s| {
            assert!(s.bytes().all(|c| c.is_ascii_digit()));
            s.parse().unwrap()
        })
        .collect();
    assert!(keys.len() == 2 && keys.iter().all(|&n| n > 0 && n < MODULUS));
    let mut value = 1;
    let mut encryption = 1;
    for _ in 0..MODULUS {
        if value == keys[0] {
            return encryption.to_string();
        }
        value = value * 7 % MODULUS;
        encryption = encryption * keys[1] % MODULUS;
    }
    panic!("Public key outside subject subgroup")
}
pub fn check() {
    assert_eq!(solve("5764801\n17807724", 1), "14897079");
    assert_eq!(solve("1\n7", 1), "1");
    assert_eq!(solve("7\n49", 1), "49");
}
