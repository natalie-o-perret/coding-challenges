use std::collections::HashMap;
pub fn solve(source: &str, turn: usize) -> usize {
    assert!(turn > 0 && turn < i32::MAX as usize);
    let start: Vec<usize> = source
        .trim()
        .split(',')
        .map(|s| {
            assert!(!s.is_empty() && s.bytes().all(|c| c.is_ascii_digit()));
            let n = s.parse().unwrap();
            assert!(n < i32::MAX as usize);
            n
        })
        .collect();
    if turn <= start.len() {
        return start[turn - 1];
    }
    let mut last = vec![0u32; turn];
    let mut overflow = HashMap::new();
    for (i, &n) in start[..start.len() - 1].iter().enumerate() {
        if n < turn {
            last[n] = (i + 1) as u32;
        } else {
            overflow.insert(n, (i + 1) as u32);
        }
    }
    let mut n = *start.last().unwrap();
    for i in start.len()..turn {
        let previous = if n < turn {
            let p = last[n];
            last[n] = i as u32;
            p
        } else {
            overflow.insert(n, i as u32).unwrap_or(0)
        };
        n = if previous == 0 {
            0
        } else {
            i - previous as usize
        };
    }
    n
}
pub fn check() {
    assert_eq!(solve("0,3,6", 2020), 436);
    assert_eq!(solve("1,3,2", 2020), 1);
    assert_eq!(solve("1,2,1", 4), 2);
    assert_eq!(solve("99999,0", 3), 0);
}
