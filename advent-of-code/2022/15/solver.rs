fn sensors(s: &str) -> Vec<[i64; 5]> {
    s.lines()
        .map(|l| {
            let n: Vec<i64> = l
                .split(|c: char| !c.is_ascii_digit() && c != '-')
                .filter(|x| !x.is_empty())
                .map(|x| x.parse().unwrap())
                .collect();
            assert_eq!(n.len(), 4);
            [
                n[0],
                n[1],
                (n[0] - n[2]).abs() + (n[1] - n[3]).abs(),
                n[2],
                n[3],
            ]
        })
        .collect()
}
pub fn coverage(s: &str, row: i64) -> i64 {
    let data = sensors(s);
    let mut intervals: Vec<_> = data
        .iter()
        .filter_map(|v| {
            let r = v[2] - (v[1] - row).abs();
            if r >= 0 {
                Some((v[0] - r, v[0] + r))
            } else {
                None
            }
        })
        .collect();
    intervals.sort_unstable();
    let mut merged: Vec<(i64, i64)> = Vec::new();
    for (a, b) in intervals {
        if let Some(last) = merged.last_mut() {
            if a <= last.1 + 1 {
                last.1 = last.1.max(b);
                continue;
            }
        }
        merged.push((a, b));
    }
    let beacons: std::collections::HashSet<_> =
        data.iter().filter(|v| v[4] == row).map(|v| v[3]).collect();
    merged.iter().map(|(a, b)| b - a + 1).sum::<i64>()
        - beacons
            .iter()
            .filter(|&&x| merged.iter().any(|&(a, b)| a <= x && x <= b))
            .count() as i64
}
pub fn distress(s: &str, bound: i64) -> i64 {
    let data = sensors(s);
    let mut stack = vec![(0, bound, 0, bound)];
    let mut found = None;
    while let Some((a, b, c, d)) = stack.pop() {
        if data.iter().any(|v| {
            (v[0] - a).abs().max((v[0] - b).abs()) + (v[1] - c).abs().max((v[1] - d).abs()) <= v[2]
        }) {
            continue;
        }
        let intersects = data
            .iter()
            .any(|v| (a - v[0]).max(0).max(v[0] - b) + (c - v[1]).max(0).max(v[1] - d) <= v[2]);
        if !intersects || a == b && c == d {
            assert!(
                a == b && c == d && found.is_none(),
                "distress beacon not unique"
            );
            found = Some(a * 4000000 + c);
        } else if b - a >= d - c {
            let mid = (a + b) / 2;
            stack.extend([(a, mid, c, d), (mid + 1, b, c, d)]);
        } else {
            let mid = (c + d) / 2;
            stack.extend([(a, b, c, mid), (a, b, mid + 1, d)]);
        }
    }
    found.expect("no distress beacon")
}
pub fn solve(s: &str, part: u8) -> String {
    if part == 1 {
        coverage(s, 2000000)
    } else {
        distress(s, 4000000)
    }
    .to_string()
}
