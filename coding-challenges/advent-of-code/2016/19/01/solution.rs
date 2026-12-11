fn solve(n: u64) -> (u64, u64) {
    assert!(n > 0);
    let (mut p, mut q) = (1, 1);
    while p <= n / 2 {
        p *= 2;
    }
    while q <= n / 3 {
        q *= 3;
    }
    (
        2 * (n - p) + 1,
        if n == q {
            n
        } else if n - q <= q {
            n - q
        } else {
            (n - q) * 2 - q
        },
    )
}
fn main() {
    assert_eq!(solve(5), (3, 2));
    assert_eq!(solve(1), (1, 1));
    let input = std::fs::read_to_string("../input.txt").unwrap();
    let n: u64 = input.trim().parse().unwrap();
    assert!(n <= i64::MAX as u64);
    println!("Rust: {}", solve(n).0);
}
