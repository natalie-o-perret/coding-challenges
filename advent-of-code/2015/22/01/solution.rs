use std::cmp::Reverse;
use std::collections::{BinaryHeap, HashMap};
use std::fs;

type State = [i32; 6];

fn effects([hp, mana, boss, shield, poison, recharge]: State) -> State {
    [
        hp,
        mana + if recharge > 0 { 101 } else { 0 },
        boss - if poison > 0 { 3 } else { 0 },
        (shield - 1).max(0),
        (poison - 1).max(0),
        (recharge - 1).max(0),
    ]
}

fn least_mana(boss: i32, damage: i32, hard: bool, hp: i32, mana: i32) -> i32 {
    let mut queue = BinaryHeap::from([Reverse((0, [hp, mana, boss, 0, 0, 0]))]);
    let mut seen = HashMap::new();
    while let Some(Reverse((spent, state))) = queue.pop() {
        if seen.get(&state).is_some_and(|&old| old <= spent) {
            continue;
        }
        seen.insert(state, spent);
        if state[2] <= 0 {
            return spent;
        }
        let mut player = state;
        player[0] -= i32::from(hard);
        if player[0] <= 0 {
            continue;
        }
        let [h, m, b, s, p, r] = effects(player);
        if b <= 0 {
            return spent;
        }
        for (spell, cost) in [53, 73, 113, 173, 229].iter().copied().enumerate() {
            if m < cost || spell == 2 && s > 0 || spell == 3 && p > 0 || spell == 4 && r > 0 {
                continue;
            }
            let mut next = [
                h + if spell == 1 { 2 } else { 0 },
                m - cost,
                b - if spell == 0 {
                    4
                } else if spell == 1 {
                    2
                } else {
                    0
                },
                if spell == 2 { 6 } else { s },
                if spell == 3 { 6 } else { p },
                if spell == 4 { 5 } else { r },
            ];
            if next[2] > 0 {
                next = effects(next);
                if next[2] > 0 {
                    next[0] -= (damage - if next[3] > 0 { 7 } else { 0 }).max(1);
                }
            }
            // Generated wins must compete with cheaper queued paths.
            if next[0] > 0 {
                queue.push(Reverse((spent + cost, next)));
            }
        }
    }
    -1
}

fn solve(source: &str, hard: bool) -> i32 {
    let stats: HashMap<_, _> = source
        .lines()
        .filter(|s| !s.trim().is_empty())
        .map(|line| {
            let (key, value) = line.split_once(':').expect("Invalid boss stat");
            (
                key.trim(),
                value.trim().parse::<i32>().expect("Invalid stat"),
            )
        })
        .collect();
    let (hp, damage) = (stats["Hit Points"], stats["Damage"]);
    assert!(hp > 0 && damage >= 0);
    least_mana(hp, damage, hard, 50, 500)
}

fn main() {
    assert_eq!(effects([10, 0, 9, 1, 1, 1]), [10, 101, 6, 0, 0, 0]);
    assert_eq!(least_mana(13, 8, false, 10, 250), 226);
    assert_eq!(least_mana(14, 8, false, 10, 250), 641);
    assert_eq!(least_mana(4, 100, false, 1, 53), 53);
    assert_eq!(least_mana(1, 8, true, 1, 500), -1);
    assert_eq!(solve("Hit Points: 55\nDamage: 8\n", false), 953);
    assert_eq!(solve("Hit Points: 55\nDamage: 8\n", true), 1289);
    println!(
        "Rust: {}",
        solve(
            &fs::read_to_string("../input.txt").expect("Cannot read input"),
            false
        )
    );
}
