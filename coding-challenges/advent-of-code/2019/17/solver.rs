#[path = "../intcode.rs"]
mod intcode;
use std::collections::HashSet;
type Point = (i64, i64);
const DIRECTIONS: [Point; 4] = [(0, -1), (1, 0), (0, 1), (-1, 0)];
fn add(p: Point, d: Point) -> Point {
    (p.0 + d.0, p.1 + d.1)
}
pub fn parse_map(text: &str) -> (HashSet<Point>, Point, usize) {
    let rows: Vec<_> = text.trim_end_matches('\n').lines().collect();
    assert!(
        !rows.is_empty() && !rows[0].is_empty() && rows.iter().all(|r| r.len() == rows[0].len()),
        "Invalid map shape"
    );
    let mut scaffold = HashSet::new();
    let mut robots = Vec::new();
    for (y, row) in rows.iter().enumerate() {
        for (x, c) in row.bytes().enumerate() {
            assert!(b".#^>v<".contains(&c), "Invalid map tile");
            let p = (x as i64, y as i64);
            if c != b'.' {
                scaffold.insert(p);
            }
            if let Some(d) = b"^>v<".iter().position(|v| *v == c) {
                robots.push((p, d));
            }
        }
    }
    assert_eq!(robots.len(), 1, "Expected one robot");
    (scaffold, robots[0].0, robots[0].1)
}
fn camera(program: &[i64]) -> (HashSet<Point>, Point, usize) {
    let output = intcode::execute(program, &[]);
    assert!(
        output.iter().all(|v| (0..=127).contains(v)),
        "Invalid camera output"
    );
    parse_map(
        &output
            .iter()
            .map(|n| char::from(*n as u8))
            .collect::<String>(),
    )
}
pub fn alignment(scaffold: &HashSet<Point>) -> i64 {
    scaffold
        .iter()
        .filter(|p| DIRECTIONS.iter().all(|d| scaffold.contains(&add(**p, *d))))
        .map(|p| p.0 * p.1)
        .sum()
}
#[derive(Clone)]
struct Candidate {
    tokens: Vec<String>,
    p: Point,
    d: usize,
    visited: HashSet<Point>,
}
pub struct Movement {
    main: Vec<usize>,
    routines: Vec<Vec<String>>,
}
fn apply(
    scaffold: &HashSet<Point>,
    mut p: Point,
    mut d: usize,
    visited: &HashSet<Point>,
    tokens: &[String],
) -> Option<Candidate> {
    let mut visited = visited.clone();
    for token in tokens {
        if token == "L" || token == "R" {
            d = (d + if token == "R" { 1 } else { 3 }) % 4;
            continue;
        }
        let count = token.parse::<usize>().ok()?;
        if count == 0 {
            return None;
        }
        for _ in 0..count {
            p = add(p, DIRECTIONS[d]);
            if !scaffold.contains(&p) {
                return None;
            }
            visited.insert(p);
        }
    }
    Some(Candidate {
        tokens: tokens.to_vec(),
        p,
        d,
        visited,
    })
}
fn candidates(
    scaffold: &HashSet<Point>,
    p: Point,
    d: usize,
    visited: &HashSet<Point>,
    tokens: &[String],
) -> Vec<Candidate> {
    let mut result = Vec::new();
    for (turn, change) in [("L", 3), ("R", 1)] {
        let direction = (d + change) % 4;
        let delta = DIRECTIONS[direction];
        let mut q = p;
        let mut covered = visited.clone();
        let mut count = 0;
        while scaffold.contains(&add(q, delta)) {
            q = add(q, delta);
            count += 1;
            covered.insert(q);
            let mut following = tokens.to_vec();
            following.push(turn.to_owned());
            following.push(count.to_string());
            if following.join(",").len() > 20 {
                break;
            }
            let turnable = [1, 3]
                .iter()
                .any(|t| scaffold.contains(&add(q, DIRECTIONS[(direction + t) % 4])));
            if turnable || covered.len() == scaffold.len() {
                result.push(Candidate {
                    tokens: following.clone(),
                    p: q,
                    d: direction,
                    visited: covered.clone(),
                });
                result.extend(candidates(scaffold, q, direction, &covered, &following));
            }
        }
    }
    result
}
fn generic_candidates(
    scaffold: &HashSet<Point>,
    p: Point,
    d: usize,
    visited: &HashSet<Point>,
    tokens: &[String],
) -> Vec<Candidate> {
    let mut actions = Vec::new();
    let last = tokens.last().map(String::as_str).unwrap_or("");
    if last != "R"
        && !(tokens.len() >= 2
            && tokens[tokens.len() - 1] == "L"
            && tokens[tokens.len() - 2] == "L")
    {
        actions.push(Candidate {
            tokens: vec!["L".into()],
            p,
            d: (d + 3) % 4,
            visited: visited.clone(),
        });
    }
    if last != "L" && last != "R" {
        actions.push(Candidate {
            tokens: vec!["R".into()],
            p,
            d: (d + 1) % 4,
            visited: visited.clone(),
        });
    }
    if tokens.is_empty() || last == "L" || last == "R" {
        let mut q = p;
        let mut covered = visited.clone();
        let mut count = 0;
        while scaffold.contains(&add(q, DIRECTIONS[d])) {
            q = add(q, DIRECTIONS[d]);
            count += 1;
            covered.insert(q);
            actions.push(Candidate {
                tokens: vec![count.to_string()],
                p: q,
                d,
                visited: covered.clone(),
            });
        }
    }
    let mut result = Vec::new();
    for mut action in actions {
        let mut following = tokens.to_vec();
        following.extend(action.tokens);
        action.tokens = following;
        if action.tokens.join(",").len() > 20 {
            continue;
        }
        if action.visited.len() == scaffold.len() {
            return vec![action];
        }
        let children = generic_candidates(
            scaffold,
            action.p,
            action.d,
            &action.visited,
            &action.tokens,
        );
        if let Some(complete) = children.iter().find(|c| c.visited.len() == scaffold.len()) {
            return vec![complete.clone()];
        }
        result.push(action);
        result.extend(children);
    }
    result
}
pub fn validate(scaffold: &HashSet<Point>, start: Point, direction: usize, m: &Movement) {
    assert!(
        !m.main.is_empty()
            && m.main.len() <= 10
            && m.routines.len() == 3
            && m.main.iter().all(|i| *i < 3)
            && m.routines
                .iter()
                .all(|r| !r.is_empty() && r.join(",").len() <= 20),
        "Invalid movement routines"
    );
    let tokens: Vec<_> = m.main.iter().flat_map(|i| m.routines[*i].clone()).collect();
    let following = apply(scaffold, start, direction, &HashSet::from([start]), &tokens)
        .expect("Route left scaffold");
    assert_eq!(
        &following.visited, scaffold,
        "Route does not cover scaffold"
    );
}
pub fn plan(scaffold: &HashSet<Point>, start: Point, direction: usize) -> Movement {
    fn search(
        scaffold: &HashSet<Point>,
        p: Point,
        d: usize,
        visited: &HashSet<Point>,
        routines: &[Vec<String>],
        main: &[usize],
        generic: bool,
    ) -> Option<Movement> {
        if visited.len() == scaffold.len() && !routines.is_empty() {
            return Some(Movement {
                main: main.to_vec(),
                routines: (0..3)
                    .map(|i| routines[if i < routines.len() { i } else { 0 }].clone())
                    .collect(),
            });
        }
        if main.len() >= 10 {
            return None;
        }
        for (i, r) in routines.iter().enumerate() {
            if let Some(c) = apply(scaffold, p, d, visited, r) {
                if (c.p, c.d, c.visited.len()) != (p, d, visited.len()) {
                    let mut next = main.to_vec();
                    next.push(i);
                    if let Some(answer) =
                        search(scaffold, c.p, c.d, &c.visited, routines, &next, generic)
                    {
                        return Some(answer);
                    }
                }
            }
        }
        if routines.len() < 3 {
            let mut options = if generic {
                generic_candidates(scaffold, p, d, visited, &[])
            } else {
                candidates(scaffold, p, d, visited, &[])
            };
            options.sort_by(|a, b| {
                b.visited
                    .len()
                    .cmp(&a.visited.len())
                    .then_with(|| b.tokens.join(",").len().cmp(&a.tokens.join(",").len()))
                    .then_with(|| a.tokens.join(",").cmp(&b.tokens.join(",")))
            });
            for c in options {
                if routines.contains(&c.tokens)
                    || (c.p, c.d, c.visited.len()) == (p, d, visited.len())
                {
                    continue;
                }
                let mut next_r = routines.to_vec();
                next_r.push(c.tokens);
                let mut next_m = main.to_vec();
                next_m.push(routines.len());
                if let Some(answer) =
                    search(scaffold, c.p, c.d, &c.visited, &next_r, &next_m, generic)
                {
                    return Some(answer);
                }
            }
        }
        None
    }
    let result = search(
        scaffold,
        start,
        direction,
        &HashSet::from([start]),
        &[],
        &[],
        false,
    )
    .or_else(|| {
        search(
            scaffold,
            start,
            direction,
            &HashSet::from([start]),
            &[],
            &[],
            true,
        )
    })
    .expect("No covering route fits movement limits");
    validate(scaffold, start, direction, &result);
    result
}
pub fn solve(text: &str, part: u8) -> String {
    let mut program = intcode::parse(text);
    let (scaffold, start, direction) = camera(&program);
    if part == 1 {
        return alignment(&scaffold).to_string();
    }
    let m = plan(&scaffold, start, direction);
    let commands = format!(
        "{}\n{}\nn\n",
        m.main
            .iter()
            .map(|i| ((b'A' + *i as u8) as char).to_string())
            .collect::<Vec<_>>()
            .join(","),
        m.routines
            .iter()
            .map(|r| r.join(","))
            .collect::<Vec<_>>()
            .join("\n")
    );
    program[0] = 2;
    let output = intcode::execute(
        &program,
        &commands.bytes().map(i64::from).collect::<Vec<_>>(),
    );
    let dust = *output.last().expect("No dust output");
    assert!(dust > 255, "No dust output");
    dust.to_string()
}
pub fn self_test() {
    let(s,_,_)=parse_map("..#..........\n..#..........\n#######...###\n#.#...#...#.#\n#############\n..#...#...#..\n..#####...^..\n");
    assert_eq!(alignment(&s), 76);
    for text in [
        "..#\n..#\n^##\n",
        "##^##\n#.#.#\n#####\n",
        "#\n#\n^\n",
        ".#.\n#^#\n",
    ] {
        let (s, p, d) = parse_map(text);
        validate(&s, p, d, &plan(&s, p, d));
    }
    let (s, p, d) = parse_map("#\n#\n^\n");
    let routine = vec!["2".into(), "L".into()];
    validate(
        &s,
        p,
        d,
        &Movement {
            main: vec![0],
            routines: vec![routine; 3],
        },
    );
    let tokens = ["2", "L", "L", "2"].map(str::to_owned);
    assert_eq!(apply(&s, p, d, &HashSet::from([p]), &tokens).unwrap().p, p);
}
