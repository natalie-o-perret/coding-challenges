use std::collections::{HashMap, HashSet};
use std::fs;

fn walk<'a>(
    edges: &HashMap<(&'a str, &'a str), u64>,
    current: &'a str,
    remaining: &[&'a str],
) -> Option<u64> {
    if remaining.is_empty() {
        return Some(0);
    }
    remaining
        .iter()
        .filter_map(|&next| {
            let distance = edges.get(&(current, next))?;
            let rest: Vec<_> = remaining
                .iter()
                .copied()
                .filter(|&city| city != next)
                .collect();
            Some(
                distance
                    .checked_add(walk(edges, next, &rest)?)
                    .expect("Route overflow"),
            )
        })
        .max()
}

fn longest_route(source: &str) -> Result<u64, &'static str> {
    let mut edges = HashMap::new();
    let mut cities = HashSet::new();
    for line in source.lines() {
        let fields: Vec<_> = line.split_whitespace().collect();
        let [start, "to", finish, "=", text] = fields.as_slice() else {
            return Err("Invalid route");
        };
        let distance = text.parse::<u64>().map_err(|_| "Invalid distance")?;
        edges.insert((*start, *finish), distance);
        edges.insert((*finish, *start), distance);
        cities.extend([*start, *finish]);
    }
    let cities: Vec<_> = cities.into_iter().collect();
    cities
        .iter()
        .filter_map(|&start| {
            let remaining: Vec<_> = cities
                .iter()
                .copied()
                .filter(|&city| city != start)
                .collect();
            walk(&edges, start, &remaining)
        })
        .max()
        .ok_or("No full route")
}

fn main() {
    assert_eq!(
        longest_route("London to Dublin = 464\nLondon to Belfast = 518\nDublin to Belfast = 141"),
        Ok(982)
    );
    assert_eq!(longest_route("A to B = 9\nA to C = 9\nB to C = 1"), Ok(18));
    assert_eq!(longest_route("A to B = 0\nB to C = 5"), Ok(5));
    assert_eq!(longest_route("A to B = 0"), Ok(0));
    for invalid in ["", "A to B = 1\nC to D = 2", "A to B = -1", "A B 1"] {
        assert!(longest_route(invalid).is_err());
    }
    let input = fs::read_to_string("../input.txt").expect("Cannot read input");
    println!("Rust: {}", longest_route(&input).expect("Invalid graph"));
}
