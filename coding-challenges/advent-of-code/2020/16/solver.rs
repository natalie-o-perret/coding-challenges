#[derive(Clone)]
struct Rule {
    name: String,
    ranges: [u64; 4],
}
fn accepts(r: &Rule, n: u64) -> bool {
    let [a, b, c, d] = r.ranges;
    (a <= n && n <= b) || (c <= n && n <= d)
}
fn number(s: &str) -> u64 {
    assert!(!s.is_empty() && s.bytes().all(|c| c.is_ascii_digit()));
    s.parse().unwrap()
}
fn search(
    c: &[Vec<usize>],
    mapping: &mut [Option<usize>],
    used: &mut [bool],
    solutions: &mut Vec<Vec<usize>>,
) {
    if solutions.len() > 1 {
        return;
    }
    let next = (0..c.len())
        .filter(|&i| mapping[i].is_none())
        .min_by_key(|&i| c[i].iter().filter(|&&r| !used[r]).count());
    let Some(col) = next else {
        solutions.push(mapping.iter().map(|x| x.unwrap()).collect());
        return;
    };
    for &r in &c[col] {
        if !used[r] {
            used[r] = true;
            mapping[col] = Some(r);
            search(c, mapping, used, solutions);
            mapping[col] = None;
            used[r] = false;
        }
    }
}
pub fn solve(source: &str, part: u8) -> u128 {
    let normal = source.replace("\r\n", "\n");
    let sections: Vec<_> = normal.trim().split("\n\n").collect();
    assert_eq!(sections.len(), 3);
    let mut rules = Vec::new();
    for line in sections[0].lines() {
        let (name, text) = line.split_once(": ").unwrap();
        assert!(!name.is_empty() && name.bytes().all(|c| c == b' ' || c.is_ascii_lowercase()));
        assert!(!rules.iter().any(|r: &Rule| r.name == name));
        let (left, right) = text.split_once(" or ").unwrap();
        let (a, b) = left.split_once('-').unwrap();
        let (c, d) = right.split_once('-').unwrap();
        let ranges = [number(a), number(b), number(c), number(d)];
        assert!(ranges[0] <= ranges[1] && ranges[2] <= ranges[3]);
        rules.push(Rule {
            name: name.to_string(),
            ranges,
        });
    }
    assert!(!rules.is_empty());
    let ticket = |s: &str| {
        let v: Vec<_> = s.split(',').map(number).collect();
        assert_eq!(v.len(), rules.len());
        v
    };
    let own: Vec<_> = sections[1].lines().collect();
    assert!(own.len() == 2 && own[0] == "your ticket:");
    let mine = ticket(own[1]);
    let mut nearby = sections[2].lines();
    assert_eq!(nearby.next(), Some("nearby tickets:"));
    let tickets: Vec<_> = nearby.map(ticket).collect();
    if part == 1 {
        return tickets
            .iter()
            .flatten()
            .filter(|&&n| !rules.iter().any(|r| accepts(r, n)))
            .map(|&n| n as u128)
            .sum();
    }
    let mut valid: Vec<_> = tickets
        .iter()
        .filter(|t| t.iter().all(|&n| rules.iter().any(|r| accepts(r, n))))
        .collect();
    valid.push(&mine);
    let candidates: Vec<Vec<_>> = (0..rules.len())
        .map(|col| {
            (0..rules.len())
                .filter(|&r| valid.iter().all(|t| accepts(&rules[r], t[col])))
                .collect()
        })
        .collect();
    let mut solutions = Vec::new();
    search(
        &candidates,
        &mut vec![None; rules.len()],
        &mut vec![false; rules.len()],
        &mut solutions,
    );
    assert_eq!(solutions.len(), 1, "Impossible or ambiguous assignment");
    solutions[0]
        .iter()
        .enumerate()
        .filter(|&(_, r)| rules[*r].name.starts_with("departure"))
        .fold(1u128, |p, (col, _)| {
            p.checked_mul(mine[col] as u128).unwrap()
        })
}
pub fn check() {
    let s="departure class: 0-1 or 4-19\nrow: 0-5 or 8-19\nseat: 0-13 or 16-19\n\nyour ticket:\n11,12,13\n\nnearby tickets:\n3,9,18\n15,1,5\n5,14,9";
    assert_eq!(solve(s, 1), 0);
    assert_eq!(solve(s, 2), 12);
    assert_eq!(solve("class: 1-3 or 5-7\nrow: 6-11 or 33-44\nseat: 13-40 or 45-50\n\nyour ticket:\n7,1,14\n\nnearby tickets:\n7,3,47\n40,4,50\n55,2,20\n38,6,12",1),71);
    let mut solutions = Vec::new();
    search(
        &[vec![0, 1], vec![0, 1]],
        &mut [None, None],
        &mut [false, false],
        &mut solutions,
    );
    assert_eq!(solutions.len(), 2);
}
