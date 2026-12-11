use std::{
    collections::{HashMap, HashSet, VecDeque},
    env, fs,
};
fn safe(ps: &[u8]) -> bool {
    let generators = ps.iter().fold(0u8, |mask, p| mask | (1 << (p / 4)));
    ps.iter()
        .all(|p| p / 4 == p % 4 || generators & (1 << (p % 4)) == 0)
}
fn solve(text: &str, extra: bool) -> usize {
    let lines: Vec<_> = text.trim().lines().collect();
    assert_eq!(lines.len(), 4);
    let mut elements: HashMap<String, [Option<u8>; 2]> = HashMap::new();
    for (floor, line) in lines.iter().enumerate() {
        assert!(line.starts_with(&format!(
            "The {} floor contains ",
            ["first", "second", "third", "fourth"][floor]
        )));
        let words: Vec<_> = line.split_whitespace().collect();
        for i in 1..words.len() {
            let kind = words[i].trim_end_matches([',', '.']);
            let (name, k) = if kind == "generator" {
                (words[i - 1], 0)
            } else if kind == "microchip" {
                (words[i - 1].strip_suffix("-compatible").unwrap(), 1)
            } else {
                continue;
            };
            assert!(name.bytes().all(|b| b.is_ascii_lowercase()));
            let pair = elements.entry(name.to_string()).or_insert([None, None]);
            assert!(pair[k].is_none());
            pair[k] = Some(floor as u8);
        }
    }
    assert!(!elements.is_empty());
    let mut pairs: Vec<_> = elements
        .values()
        .map(|p| p[0].unwrap() * 4 + p[1].unwrap())
        .collect();
    if extra {
        pairs.extend([0, 0]);
    }
    pairs.sort_unstable();
    assert!(safe(&pairs), "Unsafe initial state");
    let start = (0u8, pairs);
    let mut seen = HashSet::from([start.clone()]);
    let mut queue = VecDeque::from([(start, 0)]);
    while let Some(((e, ps), d)) = queue.pop_front() {
        if ps.iter().all(|&p| p == 15) {
            return d;
        }
        let items: Vec<_> = (0..ps.len() * 2)
            .filter(|&i| {
                if i % 2 == 0 {
                    ps[i / 2] / 4 == e
                } else {
                    ps[i / 2] % 4 == e
                }
            })
            .collect();
        for dest in [e as i16 - 1, e as i16 + 1] {
            if !(0..4).contains(&dest)
                || (dest < e as i16 && !ps.iter().any(|p| p / 4 < e || p % 4 < e))
            {
                continue;
            }
            for a in 0..items.len() {
                for b in a..items.len() {
                    let mut moved = ps.clone();
                    for item in if a == b {
                        vec![items[a]]
                    } else {
                        vec![items[a], items[b]]
                    } {
                        let v = moved[item / 2] as i16
                            + (dest - e as i16) * if item % 2 == 0 { 4 } else { 1 };
                        moved[item / 2] = v as u8;
                    }
                    if safe(&moved) {
                        moved.sort_unstable();
                        let next = (dest as u8, moved);
                        if seen.insert(next.clone()) {
                            queue.push_back((next, d + 1));
                        }
                    }
                }
            }
        }
    }
    panic!("No solution")
}
fn main() {
    let sample="The first floor contains a hydrogen-compatible microchip and a lithium-compatible microchip.\nThe second floor contains a hydrogen generator.\nThe third floor contains a lithium generator.\nThe fourth floor contains nothing relevant.";
    assert_eq!(solve(sample, false), 11);
    println!(
        "Rust: {}",
        solve(
            &fs::read_to_string("../input.txt").unwrap(),
            env::current_dir().unwrap().ends_with("02")
        )
    );
}
