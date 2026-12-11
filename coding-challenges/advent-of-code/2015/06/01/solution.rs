use std::fs;

fn coordinate(source: &str) -> (usize, usize) {
    let (x, y) = source.split_once(',').expect("Invalid coordinate");
    assert!(!x.is_empty() && x.bytes().all(|c| c.is_ascii_digit()));
    assert!(!y.is_empty() && y.bytes().all(|c| c.is_ascii_digit()));
    (x.parse().expect("Invalid x"), y.parse().expect("Invalid y"))
}

fn solve(source: &str) -> u64 {
    let mut lights = vec![0u32; 1000000];
    for line in source
        .lines()
        .map(str::trim)
        .filter(|line| !line.is_empty())
    {
        let (operation, rest) = if let Some(rest) = line.strip_prefix("turn on ") {
            ("on", rest)
        } else if let Some(rest) = line.strip_prefix("turn off ") {
            ("off", rest)
        } else if let Some(rest) = line.strip_prefix("toggle ") {
            ("toggle", rest)
        } else {
            panic!("Invalid instruction: {}", line)
        };
        let (start, end) = rest.split_once(" through ").expect("Invalid rectangle");
        let (x1, y1) = coordinate(start);
        let (x2, y2) = coordinate(end);
        assert!(
            x1 <= x2 && x2 < 1000 && y1 <= y2 && y2 < 1000,
            "Invalid bounds"
        );
        for y in y1..=y2 {
            for x in x1..=x2 {
                let value = &mut lights[y * 1000 + x];
                *value = match operation {
                    "on" => 1,
                    "off" => 0,
                    _ => 1 - *value,
                };
            }
        }
    }
    lights.into_iter().map(u64::from).sum()
}

fn main() {
    assert_eq!(solve("turn on 0,0 through 999,999"), 1000000);
    assert_eq!(solve("toggle 0,0 through 999,0"), 1000);
    assert_eq!(
        solve("turn on 0,0 through 999,999\nturn off 499,499 through 500,500"),
        999996
    );
    assert_eq!(
        solve("turn on 999,999 through 999,999\ntoggle 999,999 through 999,999"),
        0
    );
    assert_eq!(solve(""), 0);
    println!(
        "Rust: {}",
        solve(&fs::read_to_string("../input.txt").expect("Cannot read input"))
    );
}
