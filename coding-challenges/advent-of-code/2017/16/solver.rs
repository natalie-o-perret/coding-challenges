fn power(p: &[usize], index: usize, rounds: usize) -> usize {
    let (mut length, mut node) = (1, p[index]);
    while node != index {
        length += 1;
        node = p[node];
    }
    node = index;
    for _ in 0..rounds % length {
        node = p[node];
    }
    node
}
pub fn dance(source: &str, size: usize, rounds: usize) -> String {
    let mut positions: Vec<_> = (0..size).collect();
    let mut labels = positions.clone();
    for m in source.trim().split(',') {
        let args = &m[1..];
        match m.as_bytes()[0] {
            b's' => positions.rotate_right(args.parse::<usize>().unwrap() % size),
            b'x' => {
                let pair: Vec<usize> = args.split('/').map(|s| s.parse().unwrap()).collect();
                assert!(pair.len() == 2 && pair.iter().all(|&n| n < size));
                positions.swap(pair[0], pair[1]);
            }
            b'p' => {
                let pair: Vec<_> = args.split('/').collect();
                assert!(
                    pair.len() == 2
                        && pair.iter().all(|s| s.len() == 1
                            && s.as_bytes()[0] >= b'a'
                            && (s.as_bytes()[0] - b'a') < size as u8)
                );
                let (a, b) = (
                    (pair[0].as_bytes()[0] - b'a') as usize,
                    (pair[1].as_bytes()[0] - b'a') as usize,
                );
                for n in &mut labels {
                    if *n == a {
                        *n = b;
                    } else if *n == b {
                        *n = a;
                    }
                }
            }
            _ => panic!("invalid dance move"),
        }
    }
    (0..size)
        .map(|i| (b'a' + power(&labels, power(&positions, i, rounds), rounds) as u8) as char)
        .collect()
}
pub fn solve(source: &str, part: usize) -> String {
    dance(source, 16, if part == 1 { 1 } else { 1_000_000_000 })
}
