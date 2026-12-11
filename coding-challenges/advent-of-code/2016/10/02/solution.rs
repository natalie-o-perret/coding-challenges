use std::{
    collections::{HashMap, VecDeque},
    env, fs,
};
fn solve(text: &str, target: (u64, u64)) -> (Option<usize>, HashMap<usize, u64>) {
    let mut rules = HashMap::new();
    let mut initial = Vec::new();
    for line in text.trim().lines() {
        let f: Vec<_> = line.split_whitespace().collect();
        match f.as_slice() {
            ["value", v, "goes", "to", "bot", b] => {
                initial.push((b.parse::<usize>().unwrap(), v.parse::<u64>().unwrap()))
            }
            ["bot", b, "gives", "low", "to", lk, li, "and", "high", "to", hk, hi] => {
                assert!(["bot", "output"].contains(lk) && ["bot", "output"].contains(hk));
                assert!(rules
                    .insert(
                        b.parse::<usize>().unwrap(),
                        [
                            (*lk, li.parse::<usize>().unwrap()),
                            (*hk, hi.parse::<usize>().unwrap())
                        ]
                    )
                    .is_none());
            }
            _ => panic!("Invalid bot instruction"),
        }
    }
    fn give(
        kind: &str,
        id: usize,
        value: u64,
        bots: &mut HashMap<usize, Vec<u64>>,
        outputs: &mut HashMap<usize, u64>,
        queue: &mut VecDeque<usize>,
    ) {
        if kind == "output" {
            assert!(outputs.insert(id, value).is_none());
        } else {
            let chips = bots.entry(id).or_default();
            chips.push(value);
            if chips.len() == 2 {
                queue.push_back(id);
            }
        }
    }
    let (mut bots, mut outputs, mut queue) = (HashMap::new(), HashMap::new(), VecDeque::new());
    for (b, v) in initial {
        give("bot", b, v, &mut bots, &mut outputs, &mut queue);
    }
    let mut compare = None;
    while let Some(b) = queue.pop_front() {
        let chips = bots.get_mut(&b).unwrap();
        assert_eq!(chips.len(), 2);
        chips.sort_unstable();
        let (low, high) = (chips[0], chips[1]);
        chips.clear();
        if (low, high) == target {
            compare = Some(b);
        }
        for ((kind, id), v) in rules[&b].iter().copied().zip([low, high]) {
            give(kind, id, v, &mut bots, &mut outputs, &mut queue);
        }
    }
    (compare, outputs)
}
fn main() {
    let sample="value 5 goes to bot 2\nbot 2 gives low to bot 1 and high to bot 0\nvalue 3 goes to bot 1\nbot 1 gives low to output 1 and high to bot 0\nbot 0 gives low to output 2 and high to output 0\nvalue 2 goes to bot 2";
    let (c, o) = solve(sample, (2, 5));
    assert_eq!(c, Some(2));
    assert_eq!(o[&0] * o[&1] * o[&2], 30);
    let (c, o) = solve(&fs::read_to_string("../input.txt").unwrap(), (17, 61));
    println!(
        "Rust: {}",
        if env::current_dir().unwrap().ends_with("02") {
            o[&0] * o[&1] * o[&2]
        } else {
            c.expect("No matching comparison") as u64
        }
    );
}
