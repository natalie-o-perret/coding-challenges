#[path = "../../intcode.rs"]
mod intcode;
use intcode::{Event, Vm};
use std::collections::{HashMap, HashSet, VecDeque};

fn password(text: &str) -> Option<String> {
    let tail = text.split_once("typing ")?.1;
    let (digits, _) = tail.split_once(" on the keypad")?;
    (!digits.is_empty() && digits.bytes().all(|c| c.is_ascii_digit())).then(|| digits.to_owned())
}

fn section(text: &str, heading: &str) -> Vec<String> {
    let mut lines = text.lines();
    if !lines.by_ref().any(|line| line == heading) {
        return Vec::new();
    }
    lines
        .take_while(|line| line.starts_with("- "))
        .map(|line| line[2..].to_owned())
        .collect()
}

fn room(text: &str) -> (String, Vec<String>, Vec<String>) {
    let mut result = None;
    for (offset, _) in text.match_indices("== ") {
        if offset != 0 && text.as_bytes()[offset - 1] != b'\n' {
            continue;
        }
        let line = text[offset..].lines().next().unwrap();
        if let Some(name) = line.strip_prefix("== ").and_then(|s| s.strip_suffix(" ==")) {
            result = Some((name.to_owned(), &text[offset..]));
        }
    }
    let (name, tail) = result.expect("missing room description");
    (
        name,
        section(tail, "Doors here lead:"),
        section(tail, "Items here:"),
    )
}

fn exchange(vm: &mut Vm, command: Option<&str>) -> (String, Event) {
    if let Some(command) = command {
        vm.inputs
            .extend(command.bytes().chain([b'\n']).map(i64::from));
    }
    let mut output = String::new();
    // shortcut: bounded trials reject non-terminating traps, raise limits for larger adventures
    while output.len() < 100_000 {
        match vm.run_limited(1_000_000) {
            Event::Output(value) => {
                assert!((0..128).contains(&value), "non-ASCII adventure output");
                output.push(value as u8 as char);
            }
            state => return (output, state),
        }
    }
    (output, Event::Running)
}

fn safe_item(snapshot: &Vm, item: &str) -> bool {
    let mut trial = snapshot.clone();
    if exchange(&mut trial, Some(&format!("take {}", item))).1 != Event::Blocked {
        return false;
    }
    let (text, state) = exchange(&mut trial, Some("inv"));
    if state != Event::Blocked
        || !section(&text, "Items in your inventory:")
            .iter()
            .any(|s| s == item)
    {
        return false;
    }
    if exchange(&mut trial, Some(&format!("drop {}", item))).1 != Event::Blocked {
        return false;
    }
    let (text, state) = exchange(&mut trial, Some("inv"));
    state == Event::Blocked
        && !section(&text, "Items in your inventory:")
            .iter()
            .any(|s| s == item)
}

type Graph = HashMap<String, HashMap<String, String>>;

fn route(graph: &Graph, start: &str, target: &str) -> Vec<String> {
    let mut queue = VecDeque::from([(start.to_owned(), Vec::new())]);
    let mut seen = HashSet::from([start.to_owned()]);
    while let Some((current, path)) = queue.pop_front() {
        if current == target {
            return path;
        }
        for (direction, neighbour) in &graph[&current] {
            if seen.insert(neighbour.clone()) {
                let mut next = path.clone();
                next.push(direction.clone());
                queue.push_back((neighbour.clone(), next));
            }
        }
    }
    panic!("disconnected adventure map")
}

fn travel(vm: &mut Vm, graph: &Graph, current: &mut String, target: &str) {
    for direction in route(graph, current, target) {
        let (reply, state) = exchange(vm, Some(&direction));
        assert_eq!(state, Event::Blocked, "failed to follow explored route");
        *current = room(&reply).0;
    }
    assert_eq!(current, target, "route reached the wrong room");
}

fn try_subsets(vm: &Vm, held: &[String], direction: &str, index: usize) -> Option<String> {
    if index == held.len() {
        let (reply, _) = exchange(&mut vm.clone(), Some(direction));
        return password(&reply);
    }
    let mut without = vm.clone();
    assert_eq!(
        exchange(&mut without, Some(&format!("drop {}", held[index]))).1,
        Event::Blocked
    );
    try_subsets(&without, held, direction, index + 1)
        .or_else(|| try_subsets(vm, held, direction, index + 1))
}

fn solve(source: &str) -> String {
    let mut initial = Vm::new(&intcode::parse(source));
    let (text, state) = exchange(&mut initial, None);
    if let Some(code) = password(&text) {
        return code;
    }
    assert_eq!(state, Event::Blocked, "adventure did not request a command");
    let first = room(&text).0;
    let mut snapshots = HashMap::from([(first.clone(), initial.clone())]);
    let mut descriptions = HashMap::from([(first.clone(), text)]);
    let mut graph = Graph::from([(first.clone(), HashMap::new())]);
    let mut queue = VecDeque::from([first.clone()]);
    let mut items = Vec::new();
    let mut checkpoint = None;
    while let Some(current) = queue.pop_front() {
        let (_, doors, contents) = room(&descriptions[&current]);
        for item in contents {
            if safe_item(&snapshots[&current], &item) {
                items.push((current.clone(), item));
            }
        }
        for direction in doors {
            assert!(
                ["north", "south", "east", "west"].contains(&direction.as_str()),
                "unknown adventure direction"
            );
            let mut trial = snapshots[&current].clone();
            let (reply, status) = exchange(&mut trial, Some(&direction));
            if let Some(code) = password(&reply) {
                return code;
            }
            assert_eq!(
                status,
                Event::Blocked,
                "movement did not return to a prompt"
            );
            if reply.contains("Alert!") {
                checkpoint = Some((current.clone(), direction));
                continue;
            }
            let destination = room(&reply).0;
            graph
                .get_mut(&current)
                .unwrap()
                .insert(direction, destination.clone());
            if !snapshots.contains_key(&destination) {
                snapshots.insert(destination.clone(), trial);
                descriptions.insert(destination.clone(), reply);
                graph.insert(destination.clone(), HashMap::new());
                queue.push_back(destination);
            }
        }
    }
    let (location, direction) = checkpoint.expect("pressure floor not found");
    let mut vm = initial;
    let mut current = first;
    for (location, item) in &items {
        travel(&mut vm, &graph, &mut current, location);
        assert_eq!(
            exchange(&mut vm, Some(&format!("take {}", item))).1,
            Event::Blocked
        );
    }
    travel(&mut vm, &graph, &mut current, &location);
    let (inventory, status) = exchange(&mut vm, Some("inv"));
    let held = section(&inventory, "Items in your inventory:");
    assert_eq!(status, Event::Blocked);
    assert_eq!(
        held.iter().collect::<HashSet<_>>(),
        items.iter().map(|(_, item)| item).collect()
    );
    try_subsets(&vm, &held, &direction, 0).expect("no inventory subset passed the pressure floor")
}

fn main() {
    intcode::self_test();
    assert_eq!(
        password("typing 98765 on the keypad"),
        Some("98765".to_owned())
    );
    assert_eq!(password("Room 42"), None);
    assert_eq!(
        room("== Old ==\n\n== Dock ==\nDoors here lead:\n- east\n\nItems here:\n- coin\n").0,
        "Dock"
    );
    assert_eq!(
        exchange(&mut Vm::new(&[1105, 1, 0]), None).1,
        Event::Running
    );
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").expect("read input"))
    );
}
