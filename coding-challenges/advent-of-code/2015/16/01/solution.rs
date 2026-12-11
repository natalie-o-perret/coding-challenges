use std::{collections::HashSet, fs};

fn solve(source: &str, ranged: bool) -> Result<usize, &'static str> {
    let mut matches = Vec::new();
    for line in source.lines().map(str::trim).filter(|s| !s.is_empty()) {
        let (id, fields) = line
            .strip_prefix("Sue ")
            .and_then(|s| s.split_once(": "))
            .ok_or("Invalid Sue")?;
        let id = id.parse::<usize>().map_err(|_| "Invalid Sue number")?;
        let mut seen = HashSet::new();
        let mut matches_sue = true;
        for field in fields.split(", ") {
            let (key, value) = field.split_once(": ").ok_or("Invalid property")?;
            let expected = match key {
                "children" | "pomeranians" | "trees" => 3,
                "cats" => 7,
                "samoyeds" | "cars" => 2,
                "akitas" | "vizslas" => 0,
                "goldfish" => 5,
                "perfumes" => 1,
                _ => return Err("Unknown property"),
            };
            if !seen.insert(key) {
                return Err("Duplicate property");
            }
            let value = value.parse::<usize>().map_err(|_| "Invalid value")?;
            let valid = match (ranged, key) {
                (true, "cats" | "trees") => value > expected,
                (true, "pomeranians" | "goldfish") => value < expected,
                _ => value == expected,
            };
            matches_sue &= valid;
        }
        if matches_sue {
            matches.push(id);
        }
    }
    match matches.as_slice() {
        [id] => Ok(*id),
        _ => Err("Expected exactly one matching Sue"),
    }
}

fn main() {
    let sample =
        "Sue 1: cats: 7, trees: 3, pomeranians: 3\nSue 2: cats: 8, trees: 4, pomeranians: 2";
    assert_eq!(solve(sample, false), Ok(1));
    assert_eq!(solve(sample, true), Ok(2));
    assert_eq!(solve("Sue 9: cars: 2", false), Ok(9));
    for invalid in [
        "",
        "Sue 1: cats: 0",
        "Sue 1: unknown: 0",
        "Sue 1: cars: 2\nSue 2: cars: 2",
    ] {
        assert!(solve(invalid, false).is_err());
    }
    println!(
        "Rust: {}",
        solve(
            &fs::read_to_string("../input.txt").expect("Cannot read input"),
            false
        )
        .expect("Invalid input")
    );
}
