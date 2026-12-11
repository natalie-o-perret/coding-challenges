pub fn solve(source: &str, part: u8) -> u128 {
    let mut a: Vec<u128> = source
        .trim()
        .lines()
        .map(|s| {
            assert!(!s.is_empty() && s.bytes().all(|c| c.is_ascii_digit()));
            s.parse().unwrap()
        })
        .collect();
    assert!(!a.is_empty());
    a.sort_unstable();
    assert!(a[0] > 0 && a.windows(2).all(|p| p[0] < p[1]));
    a.insert(0, 0);
    a.push(a.last().unwrap().checked_add(3).unwrap());
    let gaps: Vec<_> = a.windows(2).map(|p| p[1] - p[0]).collect();
    assert!(gaps.iter().all(|&g| g <= 3), "Disconnected adapters");
    if part == 1 {
        return (gaps.iter().filter(|&&g| g == 1).count() * gaps.iter().filter(|&&g| g == 3).count())
            as u128;
    }
    let mut ways = vec![0u128; a.len()];
    ways[0] = 1;
    for i in 1..a.len() {
        for j in (0..i).rev() {
            if a[i] - a[j] > 3 {
                break;
            }
            ways[i] = ways[i].checked_add(ways[j]).unwrap();
        }
    }
    *ways.last().unwrap()
}
pub fn check() {
    let s = "16\n10\n15\n5\n1\n11\n7\n19\n6\n12\n4";
    assert_eq!(solve(s, 1), 35);
    assert_eq!(solve(s, 2), 8);
    assert_eq!(solve("3", 2), 1);
}
