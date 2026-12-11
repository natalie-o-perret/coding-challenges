use std::collections::HashMap;
use std::fs;

fn wins(hp: i64, damage: i64, armour: i64, boss: [i64; 3]) -> bool {
    let hit = (damage - boss[2]).max(1);
    let boss_hit = (boss[1] - armour).max(1);
    (boss[0] + hit - 1) / hit <= (hp + boss_hit - 1) / boss_hit
}

fn solve(source: &str, losing: bool) -> i64 {
    let stats: HashMap<_, _> = source
        .lines()
        .filter(|s| !s.trim().is_empty())
        .map(|line| {
            let (key, value) = line.split_once(':').expect("Invalid boss stat");
            (
                key.trim(),
                value.trim().parse::<i64>().expect("Invalid stat"),
            )
        })
        .collect();
    let boss = [stats["Hit Points"], stats["Damage"], stats["Armor"]];
    assert!(boss[0] > 0 && boss[1] >= 0 && boss[2] >= 0);
    let weapons = [(8, 4, 0), (10, 5, 0), (25, 6, 0), (40, 7, 0), (74, 8, 0)];
    let suits = [
        (0, 0, 0),
        (13, 0, 1),
        (31, 0, 2),
        (53, 0, 3),
        (75, 0, 4),
        (102, 0, 5),
    ];
    let rings = [
        (0, 0, 0),
        (25, 1, 0),
        (50, 2, 0),
        (100, 3, 0),
        (20, 0, 1),
        (40, 0, 2),
        (80, 0, 3),
    ];
    let mut costs = Vec::new();
    for (wc, wd, wa) in weapons {
        for (ac, ad, aa) in suits {
            for i in 0..rings.len() {
                for j in (if i == 0 { 0 } else { i + 1 })..rings.len() {
                    let (rc, rd, ra) = rings[i];
                    let (sc, sd, sa) = rings[j];
                    if wins(100, wd + ad + rd + sd, wa + aa + ra + sa, boss) != losing {
                        costs.push(wc + ac + rc + sc);
                    }
                }
            }
        }
    }
    if losing {
        *costs.iter().max().expect("No losing loadout")
    } else {
        *costs.iter().min().expect("No winning loadout")
    }
}

fn main() {
    assert!(wins(8, 5, 5, [12, 7, 2]));
    assert!(wins(100, 1, 100, [100, 1, 100]));
    assert!(!wins(100, 1, 100, [101, 1, 100]));
    assert_eq!(solve("Hit Points: 104\nDamage: 8\nArmor: 1\n", false), 78);
    assert_eq!(solve("Hit Points: 104\nDamage: 8\nArmor: 1\n", true), 148);
    println!(
        "Rust: {}",
        solve(
            &fs::read_to_string("../input.txt").expect("Cannot read input"),
            false
        )
    );
}
